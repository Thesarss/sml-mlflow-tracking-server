# Remote MLflow Tracking Server (Docker image publik)

Image Docker ini menjalankan MLflow Tracking Server untuk submission
**Membangun Sistem Machine Learning — Muhammad_Thesar**:

- Backend metadata : SQLite (`/data/mlflow.db`, di-seed dari `seed/mlflow.db`)
- Artifact store   : `/data/artifacts` (`--serve-artifacts`), di-seed dari `seed/artifacts`
- UI               : `/`
- Health check     : `/health`
- Port             : `$PORT` (default `7860`)
- Experiment       : `SML_Tuning_Remote`, run `rf_tuned_manual_logging`

Data di-seed ulang dari `seed/` setiap container start, sehingga run & artefak tetap
tersedia walau platform hosting tidak punya persistent disk (Render free, dsb).

## Deploy publik (Render free)

Image sudah di-push publik ke Docker Hub:

```
docker.io/sateayamzz/sml-mlflow-tracking:latest
```

Langkah deploy di Render (akun gratis, login dengan GitHub):

1. Buka <https://dashboard.render.com> → **New +** → **Web Service**.
2. Pilih **Deploy an existing image** (Image URL):
   `docker.io/sateayamzz/sml-mlflow-tracking:latest`
3. Name: `sml-heart-mlflow`, Region: Singapore, Instance Type: **Free**.
4. Health Check Path: `/health` (opsional; Render otomatis mendeteksi port dari env `PORT`).
5. Klik **Deploy Web Service**. URL publik permanen: `https://sml-heart-mlflow.onrender.com`.

Catatan free tier Render: service tidur setelah 15 menit tanpa akses; buka URL sekali
untuk membangunkannya (~30-60 detik). Database + artefak tetap utuh karena di-seed
setiap start.

## Build ulang image (jika data seed berubah)

```powershell
docker build -t sateayamzz/sml-mlflow-tracking:latest "remote_mlflow\docker_hosting"
docker push sateayamzz/sml-mlflow-tracking:latest
```

Setelah URL publik aktif, jalankan:

```powershell
python tools\set_mlflow_url.py --url https://sml-heart-mlflow.onrender.com
```

untuk verifikasi dan memperbarui `Membangun_model/tracking_server.txt`.
