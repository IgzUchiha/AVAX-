# Quick DockerHub Push Guide

## 🚀 Push to DockerHub (One Command)

```bash
./build-dockerhub.sh
```

When prompted:
- Username: `igz369`
- Tag: `latest`
- Push? `y`

## 📋 Manual Steps

```bash
# 1. Login to Docker Hub
docker login

# 2. Build and push (AMD64 for Phala)
docker buildx create --name multibuilder --use --driver docker-container 2>/dev/null || true
docker buildx build \
    --platform linux/amd64 \
    --tag igz369/fuel-l1-node:latest \
    --push \
    --progress=plain \
    .
```

## ✅ What's Fixed

- ✅ `--http-allowed-hosts=*` - Allows Phala proxy access
- ✅ AvalancheGo v1.13.5 - Latest stable version
- ✅ AMD64 architecture - Required for Phala

## 📦 Phala Deployment

Your `docker-compose.yaml` on Phala should use:
```yaml
image: igz369/fuel-l1-node:latest
platform: linux/amd64
```

That's it! 🎉
