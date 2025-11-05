# Deploy to Phala ALA - Quick Guide

## ✅ Your Image is Ready

**Docker Hub Image**: `igz369/fuel-l1-node:latest` (AMD64, already pushed)

## 📤 Upload to Phala

### 1. Upload `docker-compose.yaml` to Phala

**ONLY upload this file** to your Phala project:
- ✅ `docker-compose.yaml` - This uses your pre-built image

**DO NOT upload:**
- ❌ `Dockerfile` - Not needed (image already built)
- ❌ `docker-compose.yml` - Phala uses `.yaml` extension
- ❌ Source code files - Not needed

### 2. The `docker-compose.yaml` file:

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
      - ./logs:/root/.avalanchego/logs
    environment:
      - BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
      - VALIDATOR_OWNER=0xA8B60e1E068806F38974a96229Bb6312d182a0fE
      - PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE
      - NETWORK_MODE=testnet
      - CHAIN_NAME=fuel-l1
      - LOG_LEVEL=info
      - SUBNET_EVM_VERSION=v0.6.8
    networks:
      - fuel-network
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "/usr/local/bin/healthcheck.sh"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 60s

volumes:
  fuel-data:
    driver: local

networks:
  fuel-network:
    driver: bridge
```

### 3. Key Points:

- ✅ Uses `image:` (not `build:`) - pulls from Docker Hub
- ✅ `platform: linux/amd64` - ensures AMD64 architecture
- ✅ `docker-compose.yaml` (not `.yml`) - Phala requirement
- ✅ No `version:` field - removed obsolete field
- ✅ All volumes and ports configured for Phala

## 🚀 What Happens:

1. Phala will pull `igz369/fuel-l1-node:latest` from Docker Hub
2. Create container with AMD64 platform
3. Mount tappd socket automatically
4. Start the node
5. Health checks will run automatically

## 🔍 Verify Deployment:

After deployment, check:
- **Status Page**: `http://YOUR_PHALA_IP:3000`
- **RPC**: `http://YOUR_PHALA_IP:9650/ext/info`
- **Logs**: Check Phala dashboard

## ✅ That's It!

Upload `docker-compose.yaml` to Phala and deploy. The image is already built and ready!

