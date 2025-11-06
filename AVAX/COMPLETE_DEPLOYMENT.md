# Complete FUEL L1 Phala Deployment Guide

## 🎯 Full Deployment Checklist

### Step 1: Build and Push to DockerHub ✅

```bash
./build-dockerhub.sh
```

Enter:
- Username: `igz369`
- Tag: `latest`
- Push: `y`

**Image**: `igz369/fuel-l1-node:latest`

---

### Step 2: Deploy Node to Phala ✅

**Option A: Node Only**
1. Copy content from `docker-compose.yaml` to Phala dashboard
2. Ensure image is: `igz369/fuel-l1-node:latest`
3. Deploy

**Option B: Node + Oracle API (Recommended)**
```bash
./deploy-oracle-to-phala.sh
```
Then upload `docker-compose-phala-oracle.yaml` to Phala.

**Your Phala Endpoints:**
- RPC: `https://your-id-9650.dstack-pha-gpu8.phala.network`
- Status: `https://your-id-3000.dstack-pha-gpu8.phala.network`
- Oracle: `https://your-id-5001.dstack-pha-gpu8.phala.network` (if deployed)

---

### Step 3: Wait for Node Bootstrap ✅

Monitor logs on Phala dashboard. Look for:
- `✓ Node is bootstrapped`
- `✓ Blockchain is syncing`
- Health check: `healthy`

**Check bootstrap status:**
```bash
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{"chain":"X"}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/info
```

---

### Step 4: Join Network & Add as Validator ✅

**Automated:**
```bash
./add-validator.sh
```

Enter your Phala endpoint when prompted. The script will:
1. ✅ Get Node ID
2. ✅ Get Network ID
3. ✅ Check bootstrap status
4. ✅ Add node as validator
5. ✅ Verify validator status

**Manual (if needed):**
See `VALIDATOR_SETUP.md` for detailed instructions.

**Your Validator Details:**
- Node ID: (retrieved automatically)
- Validator Owner: `0xA8B60e1E068806F38974a96229Bb6312d182a0fE`
- Network ID: `5` (Fuji testnet) or custom
- Blockchain ID: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`

---

### Step 5: Deploy Oracle API + Dashboard ✅

**Option A: Deploy to Phala (Recommended)**

The Oracle API is already included if you used `deploy-oracle-to-phala.sh`.

Access dashboard:
```
https://your-phala-endpoint-5001.dstack-pha-gpu8.phala.network
```

**Option B: Run Locally**

```bash
# 1. Update .env.oracle with your Phala endpoint
export BLOCKCHAIN_BASE_URL=https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network

# 2. Start Oracle API
./start-oracle.sh

# 3. Open dashboard
open http://localhost:5001
```

**Oracle API Features:**
- ✅ Real-time polling every 1 second
- ✅ Chain ID, Block Number, Gas Price
- ✅ Network ID, Node ID, Node Version
- ✅ Currency Symbol (FUEL for Chain ID 3)
- ✅ Account balance queries
- ✅ Block information
- ✅ Transaction lookup

---

## 🔍 Verification Checklist

### Node Status
```bash
# Check node version
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/info

# Check node ID
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeID","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/info
```

### Blockchain Status
```bash
# Get chain ID
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc

# Get latest block
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

### Validator Status
```bash
# Get current validators
curl -k -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"platform.getCurrentValidators","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint/ext/bc/P
```

### Oracle Dashboard
- ✅ Open dashboard URL
- ✅ Check "Network Status" shows "Online"
- ✅ Verify all fields populate (Chain ID, Block Number, etc.)
- ✅ Verify updates every second

---

## 📊 What's Running

1. **FUEL L1 Node** (`fuel-l1-node`)
   - AvalancheGo v1.13.5
   - `--http-allowed-hosts=*` enabled
   - Ports: 9650 (RPC), 9651 (Staking), 3000 (Status)
   - Blockchain ID: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`

2. **Oracle API** (`oracle-api`) - if deployed
   - Python Flask API
   - Port: 5001
   - Real-time polling: 1 second interval
   - HTML/JavaScript dashboard

---

## 🚀 Quick Commands Reference

```bash
# 1. Push to DockerHub
./build-dockerhub.sh

# 2. Generate Phala deployment (with Oracle)
./deploy-oracle-to-phala.sh

# 3. Add validator
./add-validator.sh

# 4. Start Oracle locally (if not on Phala)
./start-oracle.sh

# 5. Test endpoints
./test-phala-endpoints.sh
```

---

## ✅ Success Criteria

- [x] Docker image pushed to DockerHub
- [x] Node deployed on Phala
- [x] Node bootstrapped and syncing
- [x] Node added as validator
- [x] Oracle API running
- [x] Dashboard showing real-time data
- [x] All endpoints responding

---

**Your Configuration:**
- DockerHub: `igz369/fuel-l1-node:latest`
- Blockchain ID: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`
- Validator Owner: `0xA8B60e1E068806F38974a96229Bb6312d182a0fE`
- Phala API Key: `phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE`

---

**🎉 Deployment Complete!**

