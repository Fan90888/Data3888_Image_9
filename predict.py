from pathlib import Path

APP_DIR = Path(__file__).resolve().parent
MODEL_ROOT = APP_DIR / "model"
CLASSES = ["Non-cancerous", "DCIS", "Invasive"]

STRATEGY_MAP = {
    "No handling": "no_strategy",
    "Mean over/under sampling": "resampling_strategy",
    "Class weights": "weights_strategy",
    "Focal loss": "focal_strategy",
    "no_strategy": "no_strategy",
    "resampling_strategy": "resampling_strategy",
    "weights_strategy": "weights_strategy",
    "focal_strategy": "focal_strategy",
}

MODEL_TYPE_MAP = {
    "ResNet18": "resnet-18",
    "ResNet18 + ABN": "resnet-18-abn",
    "resnet18": "resnet-18",
    "resnet18_abn": "resnet-18-abn",
    "abn": "resnet-18-abn",
}

_model_cache = {}
_transform = None


def _load_torch_modules():
    try:
        import torch
        from PIL import Image
        from torchvision import models, transforms
    except Exception as exc:
        raise RuntimeError(
            "Python packages torch, torchvision, and pillow are required. "
            "Install them in the Python environment used by reticulate."
        ) from exc

    return torch, Image, models, transforms


def _new_resnet18(models, torch):
    try:
        model = models.resnet18(weights=None)
    except TypeError:
        model = models.resnet18(pretrained=False)

    model.fc = torch.nn.Sequential(
        torch.nn.Dropout(p=0.5),
        torch.nn.Linear(model.fc.in_features, len(CLASSES)),
    )
    return model


def _new_abn_resnet18(models, torch):
    backbone = models.resnet18(weights=None)

    class ABNResNet18(torch.nn.Module):
        def __init__(self, base):
            super().__init__()
            self.trunk = torch.nn.Sequential(
                base.conv1,
                base.bn1,
                base.relu,
                base.maxpool,
                base.layer1,
                base.layer2,
                base.layer3,
            )
            self.attention_branch = torch.nn.Sequential(
                torch.nn.Conv2d(256, 128, kernel_size=1, bias=False),
                torch.nn.BatchNorm2d(128),
                torch.nn.ReLU(inplace=True),
                torch.nn.Conv2d(128, 1, kernel_size=1, bias=False),
                torch.nn.BatchNorm2d(1),
                torch.nn.Sigmoid(),
            )
            self.attention_classifier = torch.nn.Sequential(
                torch.nn.AdaptiveAvgPool2d((1, 1)),
                torch.nn.Flatten(),
                torch.nn.Linear(256, len(CLASSES)),
            )
            self.layer4 = base.layer4
            self.avgpool = base.avgpool
            self.fc = torch.nn.Linear(base.fc.in_features, len(CLASSES))

        def forward(self, x):
            features = self.trunk(x)
            attention = self.attention_branch(features)
            attended = features * attention
            x = self.layer4(attended)
            x = self.avgpool(x)
            x = torch.flatten(x, 1)
            return self.fc(x)

        def forward_with_attention(self, x):
            features = self.trunk(x)
            attention = self.attention_branch(features)
            attended = features * attention
            x = self.layer4(attended)
            x = self.avgpool(x)
            x = torch.flatten(x, 1)
            return self.fc(x), attention

    return ABNResNet18(backbone)


def _extract_state_dict(checkpoint):
    if not isinstance(checkpoint, dict):
        return checkpoint

    for key in ("state_dict", "model_state_dict", "model", "net"):
        value = checkpoint.get(key)
        if isinstance(value, dict):
            return value

    return checkpoint


def _strip_prefixes(state_dict):
    if not isinstance(state_dict, dict):
        return state_dict

    cleaned = {}
    for key, value in state_dict.items():
        new_key = key
        for prefix in ("module.", "model."):
            if new_key.startswith(prefix):
                new_key = new_key[len(prefix):]
        cleaned[new_key] = value
    return cleaned


def _normalise_model_request(model_type, scenario, strategy):
    model_dir = MODEL_TYPE_MAP.get(model_type, model_type)
    if model_dir not in ("resnet-18", "resnet-18-abn"):
        raise ValueError(f"Unknown model type: {model_type}")

    strategy_key = STRATEGY_MAP.get(strategy, strategy)
    if strategy_key not in set(STRATEGY_MAP.values()):
        raise ValueError(f"Unknown imbalance strategy: {strategy}")

    scenario_key = scenario
    if scenario_key == "Balanced Baseline":
        scenario_key = "Balanced"

    suffix = "_abn" if model_dir == "resnet-18-abn" else ""
    filename = f"best_{scenario_key}_{strategy_key}{suffix}.pth"
    model_path = MODEL_ROOT / model_dir / filename
    if not model_path.exists():
        raise FileNotFoundError(f"Model file not found: {model_path}")

    return model_dir, model_path


def _load_model(model_type="ResNet18", scenario="Balanced", strategy="Focal loss"):
    global _transform
    model_dir, model_path = _normalise_model_request(model_type, scenario, strategy)
    cache_key = str(model_path)
    if cache_key in _model_cache:
        return _model_cache[cache_key], _transform

    torch, _Image, models, transforms = _load_torch_modules()

    checkpoint = torch.load(str(model_path), map_location="cpu")

    if hasattr(checkpoint, "eval"):
        model = checkpoint
    else:
        state_dict = _strip_prefixes(_extract_state_dict(checkpoint))
        if model_dir == "resnet-18-abn":
            model = _new_abn_resnet18(models, torch)
        else:
            model = _new_resnet18(models, torch)
        model.load_state_dict(state_dict, strict=True)

    model.eval()

    _transform = transforms.Compose([
        transforms.Resize((224, 224)),
        transforms.ToTensor(),
        transforms.Normalize(
            mean=[0.485, 0.456, 0.406],
            std=[0.229, 0.224, 0.225],
        ),
    ])
    _model_cache[cache_key] = model
    return model, _transform


def _normalise_heatmap(heatmap):
    heatmap = heatmap.detach()
    heatmap = heatmap - heatmap.min()
    max_value = heatmap.max()
    if float(max_value) > 0:
        heatmap = heatmap / max_value
    return heatmap


def _colourise_heatmap(heatmap, palette):
    import numpy as np

    heatmap = np.clip(heatmap, 0, 1)

    if palette == "hot":
        red = np.clip(heatmap * 2.4, 0, 1)
        green = np.clip((heatmap - 0.25) * 2.0, 0, 1)
        blue = np.clip((heatmap - 0.72) * 3.6, 0, 1)
        return np.stack([red, green, blue], axis=-1) * 255

    stops = np.array([
        [0.00, 0, 28, 120],
        [0.25, 0, 180, 255],
        [0.50, 80, 230, 80],
        [0.75, 255, 220, 0],
        [1.00, 220, 0, 0],
    ], dtype=np.float32)
    flat = heatmap.reshape(-1)
    channels = [
        np.interp(flat, stops[:, 0], stops[:, channel]).reshape(heatmap.shape)
        for channel in (1, 2, 3)
    ]
    return np.stack(channels, axis=-1)


def _save_explanation_overlay(image, heatmap, output_path, palette="jet"):
    import numpy as np
    from PIL import Image

    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    heatmap = _normalise_heatmap(heatmap).detach().cpu().numpy()
    low, high = np.quantile(heatmap, [0.08, 0.98])
    if high > low:
        heatmap = np.clip((heatmap - low) / (high - low), 0, 1)

    resampling = getattr(Image, "Resampling", Image).BICUBIC
    scale = 448 / max(image.size)
    display_size = (
        max(1, int(round(image.size[0] * scale))),
        max(1, int(round(image.size[1] * scale))),
    )
    display_image = image.resize(display_size, resampling)
    heatmap_image = Image.fromarray(np.uint8(heatmap * 255)).resize(display_size, resampling)
    heatmap = np.asarray(heatmap_image, dtype=np.float32) / 255.0

    original = np.asarray(display_image, dtype=np.float32)
    colour = _colourise_heatmap(heatmap, palette)

    alpha = (0.18 + 0.54 * heatmap)[..., None]
    overlay = original * (1 - alpha) + colour * alpha
    Image.fromarray(np.uint8(np.clip(overlay, 0, 255))).save(output_path)
    return str(output_path)


def _gradcam_heatmap(model, tensor, class_index, torch):
    activations = {}
    gradients = {}

    target_layer = model.layer4[-1]

    def forward_hook(_module, _inputs, output):
        activations["value"] = output

    def backward_hook(_module, _grad_input, grad_output):
        gradients["value"] = grad_output[0]

    forward_handle = target_layer.register_forward_hook(forward_hook)
    backward_handle = target_layer.register_full_backward_hook(backward_hook)

    try:
        model.zero_grad(set_to_none=True)
        logits = model(tensor)
        logits[0, class_index].backward()

        activation = activations["value"][0]
        gradient = gradients["value"][0]
        weights = gradient.mean(dim=(1, 2))
        heatmap = torch.relu((weights[:, None, None] * activation).sum(dim=0))
        return heatmap
    finally:
        forward_handle.remove()
        backward_handle.remove()


def _abn_attention_heatmap(model, tensor, torch):
    with torch.no_grad():
        _logits, attention = model.forward_with_attention(tensor)
    return attention[0, 0]


def predict_image(
    image_path,
    model_type="ResNet18",
    scenario="Balanced",
    strategy="Focal loss",
    explanation_output_path=None,
):
    torch, Image, _models, _transforms = _load_torch_modules()
    model, transform = _load_model(model_type, scenario, strategy)

    image = Image.open(image_path).convert("RGB")
    tensor = transform(image).unsqueeze(0)

    with torch.no_grad():
        logits = model(tensor)
        probabilities = torch.softmax(logits, dim=1)[0]
        index = int(torch.argmax(probabilities).item())

    explanation_path = None
    if explanation_output_path:
        if hasattr(model, "forward_with_attention"):
            heatmap = _abn_attention_heatmap(model, tensor, torch)
            palette = "hot"
        else:
            heatmap = _gradcam_heatmap(model, tensor, index, torch)
            palette = "jet"
        explanation_path = _save_explanation_overlay(
            image,
            heatmap,
            explanation_output_path,
            palette=palette,
        )

    return {
        "label": CLASSES[index],
        "confidence": float(probabilities[index].item()),
        "explanation_path": explanation_path,
        "probabilities": {
            label: float(probabilities[i].item())
            for i, label in enumerate(CLASSES)
        },
    }
