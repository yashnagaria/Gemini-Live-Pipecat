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

Build the container image from the repository root:

```powershell
docker build -t gemini-live-pipecat .
```

Use a predictable image tag and map the backend port for local testing:

```powershell
docker run -p 7860:7860 gemini-live-pipecat
```

Run the container locally:

```powershell
docker run -p 7860:7860 gemini-live-pipecat
```

## Repository layout

- `client/` — frontend application source, package manifest, and Vite configuration
- `server/` — Python backend service, example environment file, and server code
- `Dockerfile` — container build instructions for local and production deployments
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

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.
