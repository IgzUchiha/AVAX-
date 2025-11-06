#!/bin/bash
# Rebuild and push v1.0.3 with crash fixes

set -e

echo "=========================================="
echo "Rebuilding FUEL L1 Node v1.0.3"
echo "=========================================="
echo ""
echo "Fixes in this version:"
echo "  • init-testnet.sh: set +e, non-fatal wget"
echo "  • entrypoint.sh: error handling, binary check"
echo "  • Better error messages and logging"
echo ""

# Docker Hub credentials
DOCKER_USER="igz369"
IMAGE_NAME="fuel-l1-node"
VERSION="v1.0.3"

echo "Building for linux/amd64 (Phala compatibility)..."
docker buildx build \
    --platform linux/amd64 \
    --tag ${DOCKER_USER}/${IMAGE_NAME}:${VERSION} \
    --tag ${DOCKER_USER}/${IMAGE_NAME}:latest \
    --load \
    .

if [ $? -ne 0 ]; then
    echo "❌ Build failed!"
    exit 1
fi

echo ""
echo "✅ Build successful!"
echo ""
read -p "Push to Docker Hub? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Pushing ${DOCKER_USER}/${IMAGE_NAME}:${VERSION}..."
    docker push ${DOCKER_USER}/${IMAGE_NAME}:${VERSION}
    
    echo "Pushing ${DOCKER_USER}/${IMAGE_NAME}:latest..."
    docker push ${DOCKER_USER}/${IMAGE_NAME}:latest
    
    echo ""
    echo "✅ Successfully pushed to Docker Hub!"
    echo ""
    echo "Next steps:"
    echo "  1. Update Phala docker-compose.yml to use:"
    echo "     image: ${DOCKER_USER}/${IMAGE_NAME}:${VERSION}"
    echo "  2. Redeploy on Phala"
    echo "  3. Check container logs to verify it's working"
else
    echo "Skipping push. Run manually:"
    echo "  docker push ${DOCKER_USER}/${IMAGE_NAME}:${VERSION}"
    echo "  docker push ${DOCKER_USER}/${IMAGE_NAME}:latest"
fi

