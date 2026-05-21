FROM python:3.10-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV DATA3888_PROJECT_ROOT=/app
ENV DATA3888_API_OUTPUT_DIR=/app/generated

COPY api/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt

COPY predict.py /app/predict.py
COPY model /app/model
COPY api/app.py /app/app.py

RUN mkdir -p /app/generated/uploads /app/generated/explanations

EXPOSE 7860

CMD ["sh", "-c", "uvicorn app:app --host 0.0.0.0 --port ${PORT:-7860}"]
