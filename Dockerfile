# ---- Stage 1: build (has pip, installs dependencies) ----
FROM python:3.13-slim AS build
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---- Stage 2: runtime (only what the app needs) ----
FROM python:3.13-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# pip is not needed at runtime and carries its own CVEs
RUN pip uninstall -y pip && useradd --create-home appuser

COPY --from=build /install /usr/local
WORKDIR /app
COPY app/ app/

USER appuser
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app.main:app"]
