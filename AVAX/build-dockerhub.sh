#!/bin/bash
set -e

# Build script for Docker Hub deployment
# Ensures AMD64 architecture for Phala tappd compatibility

echo "=========================================="
echo "Building FUEL L1 Node for Docker Hub"
echo "=========================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Error: Docker is not running"
    exit 1
fi

# Set Docker Hub username
if [ -z "$DOCKER_USERNAME" ]; then
    read -p "Enter your Docker Hub username: " DOCKER_USERNAME
    export DOCKER_USERNAME
fi

# Set image tag
read -p "Enter image tag (default: latest): " IMAGE_TAG_INPUT
# Extract tag if user entered full image name, otherwise use as-is
if [[ "$IMAGE_TAG_INPUT" == *"/"* ]]; then
    # User entered full image name, extract tag part
    IMAGE_TAG=$(echo "$IMAGE_TAG_INPUT" | cut -d':' -f2)
    if [ -z "$IMAGE_TAG" ]; then
        IMAGE_TAG="latest"
    fi
else
    IMAGE_TAG=${IMAGE_TAG_INPUT:-latest}
fi

IMAGE_NAME="${DOCKER_USERNAME}/fuel-l1-node:${IMAGE_TAG}"

echo ""
echo "Building Docker image: ${IMAGE_NAME}"
echo "Platform: linux/amd64 (required for Phala tappd)"
echo "=========================================="

# Ensure buildx is available and create builder if needed
if ! docker buildx ls | grep -q "multibuilder"; then
    echo "Creating buildx builder..."
    docker buildx create --name multibuilder --use --driver docker-container || true
    docker buildx use multibuilder
fi

# Build for AMD64 architecture
echo "Building with buildx for linux/amd64..."
docker buildx build \
    --platform linux/amd64 \
    --tag ${IMAGE_NAME} \
    --load \
    --progress=plain \
    .

if [ $? -eq 0 ]; then
    echo "✓ Docker image built successfully"
else
    echo "❌ Error: Docker build failed"
    exit 1
fi

# Also tag as latest if not already
if [ "$IMAGE_TAG" != "latest" ]; then
    docker tag ${IMAGE_NAME} ${DOCKER_USERNAME}/fuel-l1-node:latest
    echo "✓ Tagged as latest"
fi

echo ""
read -p "Push to Docker Hub? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Logging into Docker Hub..."
    docker login
    
    echo ""
    echo "Pushing Docker image: ${IMAGE_NAME}"
    echo "=========================================="
    
    # Push using buildx for proper AMD64 handling
    docker buildx build \
        --platform linux/amd64 \
        --tag ${IMAGE_NAME} \
        --push \
        --progress=plain \
        .
    
    if [ "$IMAGE_TAG" != "latest" ]; then
        docker buildx build \
            --platform linux/amd64 \
            --tag ${DOCKER_USERNAME}/fuel-l1-node:latest \
            --push \
            --progress=plain \
            .
    fi
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "=========================================="
        echo "✓ SUCCESS! Image pushed to Docker Hub"
        echo "=========================================="
        echo "Image: ${IMAGE_NAME}"
        if [ "$IMAGE_TAG" != "latest" ]; then
            echo "Image: ${DOCKER_USERNAME}/fuel-l1-node:latest"
        fi
        echo ""
        echo "To deploy:"
        echo "  docker pull ${IMAGE_NAME}"
        echo "  docker run -d -p 9650:9650 -p 3000:3000 -v /var/run/tappd.sock:/var/run/tappd.sock ${IMAGE_NAME}"
    else
        echo "❌ Error: Docker push failed"
        exit 1
    fi
else
    echo ""
    echo "Skipping Docker Hub push"
    echo "✓ Build completed successfully"
fi

echo ""
echo "Image built for AMD64 architecture (Phala tappd compatible)"
echo "Status page will be available on port 3000"


