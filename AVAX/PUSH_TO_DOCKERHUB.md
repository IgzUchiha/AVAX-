# Push to DockerHub - Step by Step

## 🚀 Method 1: Automated Script (Easiest)

```bash
./build-dockerhub.sh
```

**When prompted:**
1. Enter Docker Hub username: `igz369`
2. Enter image tag: `latest` (or press Enter for default)
3. Push to Docker Hub? Type `y` and press Enter

The script will:
- ✅ Build the image for AMD64 (Phala compatible)
- ✅ Tag it as `igz369/fuel-l1-node:latest`
- ✅ Push to DockerHub

## 📋 Method 2: Manual Commands

### Step 1: Login to Docker Hub
```bash
docker login
```
Enter your Docker Hub username and password.

### Step 2: Set your username
```bash
export DOCKER_USERNAME=igz369
```

### Step 3: Create buildx builder (if needed)
```bash
docker buildx create --name multibuilder --use --driver docker-container
```

### Step 4: Build and push
```bash
docker buildx build \
    --platform linux/amd64 \
    --tag igz369/fuel-l1-node:latest \
    --push \
    --progress=plain \
    .
```

## ✅ Verify Upload

After pushing, check DockerHub:
1. Go to: https://hub.docker.com/r/igz369/fuel-l1-node
2. You should see your image tagged as `latest`

## 🎯 Quick One-Liner

```bash
docker login && docker buildx create --name multibuilder --use --driver docker-container 2>/dev/null || true && docker buildx build --platform linux/amd64 --tag igz369/fuel-l1-node:latest --push --progress=plain .
```

## 📦 Image Details

- **Image name**: `igz369/fuel-l1-node:latest`
- **Platform**: `linux/amd64` (required for Phala)
- **Size**: ~600MB+ (includes AvalancheGo v1.13.5)

## 🔍 Troubleshooting

### "Docker is not running"
```bash
# Start Docker Desktop
open -a Docker
```

### "buildx not found"
```bash
# Enable buildx in Docker Desktop settings
# Or install: docker buildx install
```

### "Permission denied"
```bash
# Make sure you're logged in
docker login
```

### "Failed to push"
- Check internet connection
- Verify Docker Hub credentials
- Check Docker Hub repository exists (it will be created automatically)

---

**Your DockerHub image**: `igz369/fuel-l1-node:latest` 🐳

