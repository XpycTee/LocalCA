# Build Python dependencies with the tools needed by source-only packages.
FROM python:3.10-slim AS builder

WORKDIR /build
COPY requirements.txt .

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential libffi-dev \
    && python -m pip install --upgrade pip \
    && python -m pip install --prefix=/install --no-cache-dir -r requirements.txt \
    && rm -rf /var/lib/apt/lists/*

FROM python:3.10-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Set the working directory
WORKDIR /app

# Copy installed dependencies without the build toolchain.
COPY --from=builder /install/ /usr/local/

# Copy the entire project into the container
COPY localca_project /app/

# Expose the port the app runs on
EXPOSE 8000

# Start the application
ENTRYPOINT ["/app/start.sh"]
