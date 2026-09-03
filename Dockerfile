# syntax=docker/dockerfile:1

# ---------- Stage 1: build the frontend ----------
FROM node:20-slim AS client

WORKDIR /app/client

# Install from the lockfile first so this layer is cached across source edits
COPY client/package.json client/package-lock.json ./
RUN npm ci

# `npm run build` runs `tsc` then `vite build`, emitting /app/client/dist
COPY client/ ./
RUN npm run build


# ---------- Stage 2: run the backend ----------
FROM python:3.12 AS server

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PORT=7860

WORKDIR /app

# System-level build dependencies for the audio/image wheels
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libjpeg-dev \
    zlib1g-dev \
    libsndfile1-dev \
    && rm -rf /var/lib/apt/lists/*

# Older pip resolvers mis-handle the extras in the google-* pins, so upgrade
# before installing the pinned dependency set.
COPY server/requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && pip install --no-cache-dir -r requirements.txt

COPY server/ .
COPY --from=client /app/client/dist ./client/dist

# Secrets are never baked into the image. Supply them at runtime:
#   - Google credentials: mount a service-account key and set
#     GOOGLE_APPLICATION_CREDENTIALS, or rely on ADC when running on GCP.
#   - Voice cloning keys (only needed for the Custom-Male/Custom-Female
#     voices): mount them and set CLONE_TTS_VOICE_KEY_MALE / _FEMALE.
# See README.md > Docker deployment.

RUN useradd --create-home --uid 1000 appuser && chown -R appuser:appuser /app
USER appuser

EXPOSE 7860

HEALTHCHECK --interval=30s --timeout=5s --start-period=45s --retries=3 \
    CMD python -c "import os,urllib.request; urllib.request.urlopen('http://127.0.0.1:' + os.environ.get('PORT','7860') + '/connect/system-prompt', timeout=4)" || exit 1

CMD ["python", "server.py"]
