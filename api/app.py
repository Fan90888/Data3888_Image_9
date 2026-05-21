import os
import sys
import uuid
from pathlib import Path

from fastapi import FastAPI, File, Form, HTTPException, Request, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles


API_DIR = Path(__file__).resolve().parent
PROJECT_ROOT = Path(os.getenv("DATA3888_PROJECT_ROOT", API_DIR.parent)).resolve()
OUTPUT_DIR = Path(os.getenv("DATA3888_API_OUTPUT_DIR", API_DIR / "generated")).resolve()
UPLOAD_DIR = OUTPUT_DIR / "uploads"
EXPLANATION_DIR = OUTPUT_DIR / "explanations"

for directory in (UPLOAD_DIR, EXPLANATION_DIR):
    directory.mkdir(parents=True, exist_ok=True)

if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

try:
    from predict import predict_image
except Exception as exc:
    raise RuntimeError(
        "Could not import predict_image from predict.py. Set DATA3888_PROJECT_ROOT "
        "to the folder containing predict.py and model/."
    ) from exc


app = FastAPI(
    title="DATA3888 Image9 Prediction API",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.mount("/outputs", StaticFiles(directory=str(OUTPUT_DIR)), name="outputs")


def _public_output_url(request: Request, path: Path):
    relative_path = path.resolve().relative_to(OUTPUT_DIR)
    return str(request.url_for("outputs", path=str(relative_path)))


def _serialise_prediction(request: Request, prediction):
    result = {
        "label": prediction.get("label"),
        "confidence": prediction.get("confidence"),
        "probabilities": prediction.get("probabilities", {}),
    }

    explanation_path = prediction.get("explanation_path")
    if explanation_path:
        result["explanation_url"] = _public_output_url(request, Path(explanation_path))
    else:
        result["explanation_url"] = None

    return result


@app.get("/health")
def health():
    return {
        "status": "ok",
        "project_root": str(PROJECT_ROOT),
        "predict_py_exists": (PROJECT_ROOT / "predict.py").exists(),
        "model_dir_exists": (PROJECT_ROOT / "model").exists(),
    }


@app.post("/predict")
async def predict(
    request: Request,
    image: UploadFile = File(...),
    scenario: str = Form("Balanced"),
    strategy: str = Form("No handling"),
):
    suffix = Path(image.filename or "upload.png").suffix.lower()
    if suffix not in {".png", ".jpg", ".jpeg"}:
        suffix = ".png"

    request_id = uuid.uuid4().hex
    image_path = UPLOAD_DIR / f"{request_id}{suffix}"

    try:
        image_bytes = await image.read()
        if not image_bytes:
            raise ValueError("Uploaded image is empty.")
        image_path.write_bytes(image_bytes)

        resnet_explanation_path = EXPLANATION_DIR / f"{request_id}_resnet18.png"
        abn_explanation_path = EXPLANATION_DIR / f"{request_id}_abn.png"

        resnet = predict_image(
            str(image_path),
            model_type="ResNet18",
            scenario=scenario,
            strategy=strategy,
            explanation_output_path=str(resnet_explanation_path),
        )
        abn = predict_image(
            str(image_path),
            model_type="ResNet18 + ABN",
            scenario=scenario,
            strategy=strategy,
            explanation_output_path=str(abn_explanation_path),
        )

        return {
            "request_id": request_id,
            "scenario": scenario,
            "strategy": strategy,
            "resnet": _serialise_prediction(request, resnet),
            "abn": _serialise_prediction(request, abn),
        }
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc
