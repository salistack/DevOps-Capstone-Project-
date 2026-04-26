#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Deployment Script — DevOps Capstone Project
# Pulls latest Docker image and deploys on the app server
#
# Usage: ./scripts/deploy.sh [image_tag]
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# ── Configuration ─────────────────────────────────────────
DOCKER_IMAGE="salistack/devops-capstone-app"
IMAGE_TAG="${1:-latest}"
CONTAINER_NAME="devops-capstone-app"
HOST_PORT=3000
CONTAINER_PORT=3000

echo "═══════════════════════════════════════════════════"
echo "  Deployment Started: $(date)"
echo "  Image: ${DOCKER_IMAGE}:${IMAGE_TAG}"
echo "═══════════════════════════════════════════════════"

# ── Pull latest image ───────────────────────────────────
echo "📥 Pulling image..."
docker pull "${DOCKER_IMAGE}:${IMAGE_TAG}"

# ── Stop and remove old container ───────────────────────
echo "🛑 Stopping old container..."
docker stop "${CONTAINER_NAME}" 2>/dev/null || true
docker rm "${CONTAINER_NAME}" 2>/dev/null || true

# ── Run new container ──────────────────────────────────
echo "🚀 Starting new container..."
docker run -d \
    --name "${CONTAINER_NAME}" \
    --restart unless-stopped \
    -p "${HOST_PORT}:${CONTAINER_PORT}" \
    -e NODE_ENV=production \
    -e APP_VERSION="${IMAGE_TAG}" \
    -v /opt/devops-capstone/logs:/app/logs \
    "${DOCKER_IMAGE}:${IMAGE_TAG}"

# ── Health check ────────────────────────────────────────
echo "⏳ Waiting for app to start..."
sleep 5

if curl -sf "http://localhost:${HOST_PORT}/health" > /dev/null; then
    echo "✅ Application is healthy!"
    curl -s "http://localhost:${HOST_PORT}/health" | python3 -m json.tool 2>/dev/null || true
else
    echo "❌ Health check failed!"
    docker logs "${CONTAINER_NAME}" --tail 20
    exit 1
fi

# ── Cleanup old images ─────────────────────────────────
echo "🗑️  Cleaning up dangling images..."
docker image prune -f

echo "═══════════════════════════════════════════════════"
echo "  Deployment Completed: $(date)"
echo "  App URL: http://$(hostname -I | awk '{print $1}'):${HOST_PORT}"
echo "═══════════════════════════════════════════════════"
