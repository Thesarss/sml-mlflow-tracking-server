#!/bin/sh
set -eu

# Seed data setiap kali container start (free tier hosting tidak punya persistent storage).
mkdir -p /data/artifacts
cp -f /app/seed/mlflow.db /data/mlflow.db
rm -rf /data/artifacts
mkdir -p /data/artifacts
cp -r /app/seed/artifacts/. /data/artifacts/

# PORT diisi otomatis oleh platform hosting; default 7860.
LISTEN_PORT="${PORT:-7860}"

# Konfigurasi server MLflow (sama seperti flag `mlflow server --serve-artifacts ...`).
# Memakai waitress (single process) agar hemat RAM: ~170 MB, muat di free tier 256 MB.
export _MLFLOW_SERVER_FILE_STORE="sqlite:////data/mlflow.db"
export _MLFLOW_SERVER_REGISTRY_STORE="sqlite:////data/mlflow.db"
export _MLFLOW_SERVER_ARTIFACT_ROOT="mlflow-artifacts:/"
export _MLFLOW_SERVER_ARTIFACT_DESTINATION="/data/artifacts"
export _MLFLOW_SERVER_SERVE_ARTIFACTS="true"

exec python -m waitress \
  --host=0.0.0.0 \
  --port="$LISTEN_PORT" \
  --ident=mlflow \
  --threads=8 \
  mlflow.server:app
