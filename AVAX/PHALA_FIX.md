# Phala Deployment Fix

## Problem
Phala is trying to build from a Dockerfile that doesn't exist:
```
failed to solve: failed to read dockerfile: open Dockerfile: no such file or directory
```

## Solution
Use `docker-compose-phala.yml` which pulls from DockerHub instead of building.

## Steps

### 1. Push Image to DockerHub
```bash
./build-dockerhub.sh
```
Enter:
- Username: `igz369`
- Tag: `latest`
- Push: `y`

### 2. Copy docker-compose-phala.yml to Phala
Copy the ENTIRE contents of `docker-compose-phala.yml` and paste into Phala dashboard.

**Important:** Make sure it has:
- ✅ `image: igz369/fuel-l1-node:latest` (NO `build:` section)
- ✅ `platform: linux/amd64`
- ✅ All environment variables

### 3. Deploy on Phala
Phala will automatically pull the image from DockerHub.

---

## File Contents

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
      - CHAIN_NAME=fuel-l1
      - LOG_LEVEL=info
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
```

---

**✅ This file has NO `build:` section - it only uses `image:` to pull from DockerHub!**

