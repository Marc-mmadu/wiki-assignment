#!/bin/sh
set -e

echo "[start.sh] Starting Docker daemon..."
dockerd-entrypoint.sh dockerd >/var/log/dockerd.log 2>&1 &

echo "[start.sh] Waiting for Docker daemon to be ready..."
until docker info >/dev/null 2>&1; do
  echo "[start.sh] Still waiting for Docker daemon..."
  sleep 1
done
echo "[start.sh] Docker daemon is ready!"

# 3) Build FastAPI image
echo "[start.sh] Building wiki-fastapi image..."
cd /workspace/wiki-service
docker build -t wiki-fastapi:latest .

# 4) Create k3d cluster and expose port 8080 on the container
echo "[start.sh] Creating k3d cluster..."
k3d cluster create wiki-cluster \
  --port 8080:80@loadbalancer

# 5) Import the image into the cluster
echo "[start.sh] Importing image into k3d..."
k3d image import wiki-fastapi:latest -c wiki-cluster

# 6) Install the Helm chart
echo "[start.sh] Installing Helm chart..."
cd /workspace/wiki-chart
helm install wiki . \
  --set fastapi.image_name=wiki-fastapi \
  --set fastapi.image_tag=latest

echo "[start.sh] Setup complete. Keeping container running."
# 7) Keep the container running
tail -f /dev/null

