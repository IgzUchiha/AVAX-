# Validator Setup Guide

## Overview

After deploying your FUEL L1 node to Phala, you can add it as a validator to participate in network consensus.

## Prerequisites

1. ✅ Node deployed and running on Phala
2. ✅ Node fully bootstrapped (check logs)
3. ✅ Node ID retrieved
4. ✅ Validator owner address has sufficient balance

## Step 1: Get Node Information

### Get Node ID
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeID","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/info
```

### Get Network ID
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/info
```

### Check Bootstrap Status
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{"chain":"X"}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/info
```

## Step 2: Add Validator

### Using Avalanche CLI (if available)

```bash
avalanche subnet addValidator \
  --subnet-name fuel-l1 \
  --node-id YOUR_NODE_ID \
  --start-time $(date -u +%s) \
  --end-time $(date -u -d "+30 days" +%s) \
  --weight 20
```

### Using Platform API (RPC)

Add validator via Platform API (requires admin API access):

```bash
curl -X POST \
  --data '{
    "jsonrpc":"2.0",
    "id":1,
    "method":"platform.addValidator",
    "params":{
      "nodeID":"YOUR_NODE_ID",
      "startTime":'$(date +%s)',
      "endTime":'$(date -d "+30 days" +%s)',
      "weight":20,
      "rewardAddress":"'${VALIDATOR_OWNER}'"
    }
  }' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/bc/P
```

## Step 3: Verify Validator Status

```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"platform.getCurrentValidators","params":{}}' \
  -H 'Content-Type: application/json' \
  https://your-phala-endpoint-9650.dstack-pha-gpu8.phala.network/ext/bc/P
```

## Important Notes

1. **Validator Owner**: `0xA8B60e1E068806F38974a96229Bb6312d182a0fE`
   - This address must have sufficient balance for staking
   - Used for validator rewards

2. **Node Requirements**:
   - Node must be fully bootstrapped
   - Node must be online and responsive
   - Sufficient uptime for validator operations

3. **Network Configuration**:
   - Your node is on Network ID: 5 (Fuji testnet) or custom network
   - Blockchain ID: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`

## Troubleshooting

### Node not bootstrapped
- Wait for bootstrap to complete (check logs)
- Ensure network connectivity
- Check bootstrap IPs/IDs configuration

### Cannot add validator
- Verify node is fully synced
- Check validator owner has sufficient balance
- Ensure correct network ID and blockchain ID

### Validator not appearing
- Wait a few minutes for network propagation
- Check validator is within start/end time window
- Verify node is online and connected

---

**Your Validator Owner**: `0xA8B60e1E068806F38974a96229Bb6312d182a0fE`

