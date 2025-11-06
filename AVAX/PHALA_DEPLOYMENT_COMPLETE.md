# Complete Phala Deployment Guide

## 🎯 Full Deployment Steps

### Step 1: Build and Push to DockerHub

```bash
./build-dockerhub.sh
```

Enter:
- Username: `igz369`
- Tag: `latest`
- Push: `y`

### Step 2: Deploy to Phala

**Option A: Node Only (Simple)**
1. Copy `docker-compose.yaml` content to Phala dashboard
2. Image: `igz369/fuel-l1-node:latest`
3. Deploy

**Option B: Node + Oracle API (Recommended)**
1. Run: `./deploy-oracle-to-phala.sh`
2. Upload `docker-compose-phala-oracle.yaml` to Phala
3. Deploy both services

### Step 3: Wait for Bootstrap

Monitor logs on Phala dashboard:
- Node should bootstrap automatically
- Wait for "bootstrapped" status
- Verify blockchain is syncing

### Step 4: Add as Validator

See `VALIDATOR_SETUP.md` for detailed instructions.

Quick check:
```bash
# Get node ID
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeID","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/info
```

### Step 5: Oracle API Dashboard

**If deployed to Phala:**
- Access: `https://your-phala-endpoint-5001.dstack-pha-gpu8.phala.network`
- Dashboard polls every second automatically

**If running locally:**
```bash
./start-oracle.sh
```
- Access: `http://localhost:5001`

## ✅ What's Deployed

1. **FUEL L1 Node**
   - AvalancheGo v1.13.5
   - `--http-allowed-hosts=*` (allows Phala proxy)
   - Blockchain ID: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`
   - Ports: 9650 (RPC), 9651 (Staking), 3000 (Status)

2. **Oracle API** (if deployed)
   - Python Flask API
   - Real-time polling (every 1 second)
   - HTML/JavaScript dashboard
   - Connects to node via internal network

## 🔍 Verification

### Check Node Status
```bash
curl -k https://your-phala-endpoint-3000.dstack-pha-gpu8.phala.network
```

### Check RPC Endpoints
```bash
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/info
```

### Check Blockchain
```bash
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

## 📊 Oracle Dashboard Features

- ✅ Real-time updates every 1 second
- ✅ Chain ID, Block Number, Gas Price
- ✅ Network ID, Node ID, Node Version
- ✅ Currency Symbol (FUEL for Chain ID 3)
- ✅ Account balance queries
- ✅ Block information
- ✅ Transaction lookup

## 🚀 Quick Start Commands

```bash
# 1. Push to DockerHub
./build-dockerhub.sh

# 2. Generate Phala deployment file
./deploy-oracle-to-phala.sh

# 3. Upload docker-compose-phala-oracle.yaml to Phala

# 4. Deploy on Phala dashboard

# 5. Wait for bootstrap, then verify
./test-phala-python.py
```

---

**Your DockerHub Image**: `igz369/fuel-l1-node:latest`
**Your Blockchain ID**: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`
**Your Validator Owner**: `0xA8B60e1E068806F38974a96229Bb6312d182a0fE`

