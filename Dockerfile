# Stage 1: Builder / test stage
FROM python:3.12-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /build

COPY app/requirements.txt .
RUN pip install --prefix=/install -r requirements.txt

COPY app/ /build/app/
RUN PYTHONPATH=/build python -m unittest discover -s /build/app -p "test_*.py" -v


# Stage 2: Minimal runtime stage
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080 \
    APP_VERSION=0.1.0

WORKDIR /app

# Create a dedicated non-root user and group
RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser

# Copy only runtime dependencies and application code (exclude tests)
COPY --from=builder /install /usr/local
COPY --chown=appuser:appgroup app/main.py /app/main.py

USER appuser:appgroup

EXPOSE 8080

CMD ["python", "/app/main.py"]
