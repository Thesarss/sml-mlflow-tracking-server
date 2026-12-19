FROM python:3.12-slim

ENV PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

RUN pip install --no-cache-dir "sqlalchemy<2.1" "waitress<4" mlflow==2.19.0

RUN useradd -m -u 1000 appuser

WORKDIR /app
COPY entrypoint.sh /app/entrypoint.sh
COPY seed /app/seed
RUN chmod +x /app/entrypoint.sh && mkdir -p /data/artifacts && chown -R appuser:appuser /data /app

USER appuser
EXPOSE 7860

CMD ["/app/entrypoint.sh"]
