# DATA3888 Image9 Prediction API

FastAPI backend for running the PyTorch prediction code outside shinyapps.io.

The API reuses the project root files:

- `predict.py`
- `model/`

It exposes:

- `GET /health`
- `POST /predict`

## Local Run

From the project root:

```bash
cd /Users/fanjiayi/Desktop/Data3888_Image9
python -m venv api/.venv
source api/.venv/bin/activate
pip install -r api/requirements.txt
uvicorn api.app:app --host 127.0.0.1 --port 8000
```

Test:

```bash
curl -X POST http://127.0.0.1:8000/predict \
  -F "image=@www/class_dcis.png" \
  -F "scenario=Balanced" \
  -F "strategy=No handling"
```

## Docker Run

Build from the project root:

```bash
docker build -f api/Dockerfile -t data3888-image9-api .
docker run --rm -p 7860:7860 data3888-image9-api
```

Then open:

```text
http://127.0.0.1:7860/health
```

## Response Shape

`POST /predict` returns JSON:

```json
{
  "request_id": "...",
  "scenario": "Balanced",
  "strategy": "No handling",
  "resnet": {
    "label": "DCIS",
    "confidence": 0.87,
    "probabilities": {},
    "explanation_url": "https://..."
  },
  "abn": {
    "label": "DCIS",
    "confidence": 0.81,
    "probabilities": {},
    "explanation_url": "https://..."
  }
}
```

## Deployment Note

For Railway, deploy the project root from GitHub. `railway.json` tells Railway to build with `api/Dockerfile`, and the Dockerfile reads Railway's `$PORT` at startup.

After deployment, open the generated Railway domain and check:

```text
https://YOUR-RAILWAY-DOMAIN/health
```

The prediction endpoint is:

```text
https://YOUR-RAILWAY-DOMAIN/predict
```

For Hugging Face Spaces, choose a Docker Space and use the project root as the repository contents so the Dockerfile can copy `predict.py` and `model/`.

Shiny should call this API instead of using `reticulate` on shinyapps.io.
