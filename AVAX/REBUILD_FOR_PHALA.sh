#!/bin/bash

# Rebuild and push Docker image with --http-allowed-hosts=* fix

set -e

echo "=========================================="
echo "Rebuilding Docker Image for Phala"
echo "=========================================="
echo ""
echo "This will rebuild the image with --http-allowed-hosts=* fix"
echo ""

# Verify fix is in entrypoint.sh
if ! grep -q "http-allowed-hosts" entrypoint.sh; then
    echo "❌ Error: --http-allowed-hosts=* not found in entrypoint.sh"
    exit 1
fi

echo "✅ Verified: --http-allowed-hosts=* is in entrypoint.sh"
echo ""

# Build and push
echo "Building and pushing to DockerHub..."
echo ""

./build-dockerhub.sh

echo ""
echo "=========================================="
echo "✅ Image rebuilt and pushed!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "  1. Go to Phala dashboard"
echo "  2. Restart/redeploy the container"
echo "  3. Wait 1-2 minutes for bootstrap"
echo "  4. Run: ./VERIFY_PHALA_NODE.sh"
echo ""

