# Gemini Live Pipecat

![License](https://img.shields.io/badge/License-MIT-yellow.svg)

A real-time voice streaming project with a Python backend and a TypeScript/Vite frontend. This repository includes server code, client code, and deployment documentation.

## Overview

This project captures microphone audio in the browser, sends it to a local backend, and returns generated audio responses in real time. It is designed to run locally or inside a container while illustrating a full end-to-end voice pipeline.

## Features

- Real-time audio transport between browser and backend
- Frontend built with Vite and TypeScript
- Python backend using FastAPI and WebSocket handling
- Local development and Docker-ready deployment support
- Example environment configuration for secure setup

## Prerequisites

- Python 3.8 or newer
- Node.js and npm
- Docker (optional)
- Google Cloud SDK (`gcloud`) if deploying to Cloud Run

## Setup

### 1. Clone the repository

```powershell
git clone https://github.com/yashnagaria/Gemini-Live-Pipecat.git
cd Gemini-Live-Pipecat
```

### 2. Install backend dependencies

```powershell
cd server
python -m venv venv
# On Windows
venv\Scripts\activate
pip install -r requirements.txt
```

### 3. Configure environment variables

Copy the example file and update the values before running the backend.

```powershell
cd server
copy .env.example .env
```

Open `server/.env` and set the credentials and voice configuration values.

> Keep secret values out of source control. Use `server/.env.example` as the template and do not commit the generated `server/.env` file.

### 4. Install frontend dependencies

```powershell
cd ../client
npm install
```

## Quick start

1. Start the backend server in the `server` folder.
2. Start the frontend client in the `client` folder.
3. Open the URL shown by Vite in your browser.

## Running locally

### Start the backend server

```powershell
cd server
python server.py
```

### Start the frontend client

```powershell
cd ../client
npm run dev
```

Open the URL shown by Vite in your browser to use the application.

## Docker deployment

The image is built in two stages: the Vite frontend is compiled with Node, and
the resulting `client/dist` bundle is copied into the Python image, which serves
both the API and the static files on a single port. No secrets are baked into
the image — credentials are supplied at runtime.

### 1. Build

Build from the repository root, so the build context contains both `client/` and
`server/`:

```powershell
docker build -t gemini-live-pipecat .
```

### 2. Provide credentials

The backend talks to Vertex AI, so the container needs a Google Cloud identity:

- **Off GCP** (laptop, on-prem, another cloud): mount a service-account key and
  point `GOOGLE_APPLICATION_CREDENTIALS` at the path *inside* the container.
- **On GCP** (Cloud Run, GCE, GKE): attach a service account to the workload and
  leave `GOOGLE_APPLICATION_CREDENTIALS` unset — Application Default
  Credentials are picked up automatically.

The service account needs Vertex AI access, plus Cloud Text-to-Speech and Cloud
Speech-to-Text if you use the `tts-llm-stt` bot type. Enable those APIs on the
project first.

### 3. Run

```powershell
docker run --rm -p 7860:7860 `
  -e GCP_PROJECT_ID=your-gcp-project-id `
  -e GCP_LOCATION=us-central1 `
  -e GOOGLE_APPLICATION_CREDENTIALS=/secrets/service-account-key.json `
  -v ${PWD}/secrets:/secrets:ro `
  gemini-live-pipecat
```

Then open <http://localhost:7860>.

Or with Compose, which reads `server/.env` and mounts `./secrets` for you:

```powershell
docker compose up --build
```

### Runtime configuration

| Variable | Required | Purpose |
| --- | --- | --- |
| `GCP_PROJECT_ID` | Yes | Vertex AI project. Startup fails with a clear error if unset. |
| `GCP_LOCATION` | No | Vertex AI region, defaults to `us-central1`. |
| `GOOGLE_APPLICATION_CREDENTIALS` | Off GCP only | Path to a mounted service-account key. |
| `GEMINI_API_KEY` | Only for one model | Needed just for `gemini-3.1-flash-live-preview`, which uses AI Studio rather than Vertex AI. |
| `CLONE_TTS_VOICE_KEY_MALE` / `_FEMALE` | Only for cloned voices | Paths to mounted voice-cloning keys, used by the `Custom-Male` / `Custom-Female` voices. |
| `PORT` | No | Listen port, defaults to `7860`. |

Put secrets in `./secrets/` (gitignored, and excluded from the build context) and
mount that folder rather than copying keys into the image.

### Deploying to Cloud Run

The backend hands the browser a `wss://` URL when it detects Cloud Run, so the
service works behind the managed TLS endpoint with no extra configuration. These
are long-lived WebSocket connections, so the defaults need adjusting:

```powershell
gcloud run deploy gemini-live-pipecat `
  --source . `
  --region us-central1 `
  --service-account your-sa@your-project.iam.gserviceaccount.com `
  --set-env-vars GCP_PROJECT_ID=your-gcp-project-id,GCP_LOCATION=us-central1 `
  --timeout 3600 `
  --session-affinity `
  --cpu-boost `
  --min-instances 1 `
  --allow-unauthenticated
```

`--timeout 3600` keeps calls from being cut off mid-conversation,
`--session-affinity` keeps a client pinned to the instance holding its pipeline,
and `--min-instances 1` avoids a cold start on the first connection.

> The `/ws` endpoint has no authentication and CORS is open to all origins.
> Anyone with the URL can start a session against your Vertex AI quota, so put
> the service behind IAP or add an auth check before exposing it publicly.

## Repository layout

- `client/` — frontend application source, package manifest, and Vite configuration
- `server/` — Python backend service, example environment file, and server code
- `Dockerfile` — container build instructions for local and production deployments
- `docker-compose.yml` — local container run with `server/.env` and mounted secrets
- `.dockerignore` — keeps secrets, dependencies, and build output out of the build context
- `secrets/` — gitignored folder for keys mounted into the container at runtime
- `README.md` — project documentation and usage guidance

## Contributing

1. Fork the repository
2. Create a new branch
3. Commit your changes with a clear message
4. Push the branch to GitHub
5. Open a pull request

### Recommended branch naming

- `feature/short-description`
- `fix/short-description`
- `docs/short-description`

## Troubleshooting

- If the frontend does not reload, stop the dev server and restart `npm run dev`.
- If the backend cannot start, verify `server/.env` and required credentials.
- If Docker fails to build, ensure the current working directory is the repository root.
- If a call drops immediately, check the container logs: a missing `GCP_PROJECT_ID` or unreadable credentials file surfaces there rather than in the browser.

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.
