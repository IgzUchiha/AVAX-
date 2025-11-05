# Phala ALA Deployment Guide

## ✅ Image Already Built and Pushed

Your Docker image is available on Docker Hub:
```
igz369/fuel-l1-node:latest
```

## 📋 Phala Deployment Configuration

For Phala ALA deployment, use `docker-compose.yaml` (not `.yml`). This file is configured to:

1. **Use pre-built image** from Docker Hub (no build required)
2. **Specify AMD64 platform** explicitly
3. **Mount Phala tappd socket** at `/var/run/tappd.sock`
4. **Expose required ports**: 9650 (RPC), 9651 (staking), 3000 (status page)

## 🚀 Deployment Steps

### 1. Upload Files to Phala

Upload these files to your Phala project:
- `docker-compose.yaml` (required - Phala uses .yaml extension)
- `.env` (optional - for environment variables)

**Important**: Do NOT upload:
- `Dockerfile` (not needed - using pre-built image)
- `docker-compose.yml` (Phala prefers .yaml)
- Source code files (not needed)

### 2. Phala Configuration

In Phala Cloud:
1. Navigate to your project
2. Upload `docker-compose.yaml`
3. Ensure environment variables are set:
   - `BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`
   - `NETWORK_MODE=testnet`
   - `PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE`

### 3. Verify Deployment

After deployment, check:
- **Status Page**: `http://YOUR_PHALA_IP:3000`
- **RPC Endpoint**: `http://YOUR_PHALA_IP:9650`
- **Logs**: Check Phala dashboard logs

## 🔧 Troubleshooting

### Issue: "failed to read dockerfile"

**Solution**: Make sure you're using `docker-compose.yaml` (not `.yml`) and it references the pre-built image with `image:` instead of `build:`.

### Issue: Architecture mismatch

**Solution**: The `docker-compose.yaml` includes `platform: linux/amd64` to ensure correct architecture.

### Issue: tappd socket not found

**Solution**: This is normal - Phala will provide the socket automatically. The volume mount is configured correctly.

## 📊 What Phala Will Do

1. Pull `igz369/fuel-l1-node:latest` from Docker Hub
2. Create container with AMD64 platform
3. Mount tappd socket automatically
4. Start the node with environment variables
5. Run health checks every 30 seconds

## ✅ Expected Logs

You should see:
```
Starting FUEL L1 Blockchain Node
Running testnet initialization...
Starting status server on port 3000...
Starting AvalancheGo...
```

## 🌐 Access Points

- **Status Page**: Port 3000 (shows node configuration and RPC endpoints)
- **RPC API**: Port 9650 (for blockchain queries)
- **Staking**: Port 9651 (for validator operations)

---

**Ready for Phala ALA Deployment** ✅
