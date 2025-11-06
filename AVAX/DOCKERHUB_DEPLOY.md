# DockerHub Deployment Guide

## Quick Fixes Applied ✅

1. **Added `--http-allowed-hosts=*` flag** - Allows Phala proxy to access RPC endpoints
2. **Upgraded AvalancheGo** - Updated to v1.13.5 (latest stable)
3. **Removed obsolete version field** - Updated docker-compose.yml

## 🚀 Push to DockerHub

### Step 1: Build and Push

```bash
./build-dockerhub.sh
```

When prompted:
- **Docker Hub username**: `igz369` (or your username)
- **Image tag**: `latest` (or specific version like `v1.0.0`)
- **Push to Docker Hub?**: `y`

### Step 2: Manual Build & Push (Alternative)

```bash
# Set your Docker Hub username
export DOCKER_USERNAME=igz369

# Login to Docker Hub
docker login

# Build for AMD64 (required for Phala)
docker buildx create --name multibuilder --use --driver docker-container 2>/dev/null || true
docker buildx use multibuilder

# Build and push
docker buildx build \
    --platform linux/amd64 \
    --tag ${DOCKER_USERNAME}/fuel-l1-node:latest \
    --push \
    --progress=plain \
    .
```

### Step 3: Verify on DockerHub

Visit: `https://hub.docker.com/r/igz369/fuel-l1-node`

You should see your image tagged as `latest`.

## 📦 Deploy to Phala

### Option 1: Update Phala docker-compose.yaml

Your Phala `docker-compose.yaml` should reference the DockerHub image:

```yaml
services:
  fuel-l1-node:
    image: igz369/fuel-l1-node:latest
    platform: linux/amd64
    container_name: fuel-l1-node
    ports:
      - "9650:9650"
      - "9651:9651"
      - "3000:3000"
    volumes:
      - /var/run/tappd.sock:/var/run/tappd.sock
      - fuel-data:/root/.avalanchego
    environment:
      - BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
      - VALIDATOR_OWNER=0xA8B60e1E068806F38974a96229Bb6312d182a0fE
      - PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE
      - NETWORK_MODE=testnet
    restart: unless-stopped
```

### Option 2: Upload docker-compose.yaml to Phala

1. Go to your Phala dashboard
2. Upload or edit `docker-compose.yaml` file
3. Use the image: `igz369/fuel-l1-node:latest`
4. Deploy

## ✅ What Changed

### Dockerfile
- ✅ Upgraded AvalancheGo: `v1.11.11` → `v1.13.5`
- ✅ AMD64 architecture enforced (required for Phala)

### entrypoint.sh
- ✅ Added `--http-allowed-hosts=*` flag
- ✅ This allows Phala proxy to access RPC endpoints without 403 errors

### docker-compose.yml
- ✅ Removed obsolete `version` field
- ✅ Ready for Phala deployment

## 🔍 Verify Deployment

After deploying to Phala, test the endpoints:

```bash
# Test RPC endpoint (should work now with --http-allowed-hosts=*)
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
  -H 'Content-Type: application/json' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/info

# Test blockchain RPC
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
  -H 'Content-Type: application/json' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

## 📝 DockerHub Image Tags

Recommended tags:
- `latest` - Always points to most recent version
- `v1.0.0` - Specific version tag
- `phala` - Phala-optimized build

To tag multiple versions:
```bash
docker tag igz369/fuel-l1-node:latest igz369/fuel-l1-node:v1.0.0
docker push igz369/fuel-l1-node:v1.0.0
```

## 🎯 Next Steps

1. ✅ Build and push to DockerHub: `./build-dockerhub.sh`
2. ✅ Update Phala deployment with new image
3. ✅ Verify RPC endpoints work (no more 403 errors)
4. ✅ Test blockchain functionality

---

**Your DockerHub image**: `igz369/fuel-l1-node:latest`

