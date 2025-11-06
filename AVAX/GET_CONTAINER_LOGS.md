# How to Get Container Logs from Phala

## Problem
The container is restarting every 10-15 seconds. Kernel logs only show network events, not the actual crash reason.

## Steps to Find Container Logs

### Option 1: Phala Dashboard (Easiest)

1. **Go to Phala Dashboard**
   - Open: `https://cloud.phala.network` (or your Phala dashboard URL)
   - Navigate to your project: `fuel-l1-node`

2. **Find Container Logs**
   - Click on **"Logs & Containers"** tab
   - You should see `fuel-l1-node` container listed
   - Click on the container name or "View Logs" button

3. **What to Look For**
   Look for these messages (these are from YOUR container):
   ```
   ==========================================
   Starting FUEL L1 Blockchain Node
   ==========================================
   Blockchain ID: 2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
   ```
   
   Then look for errors like:
   - `❌ ERROR:`
   - `⚠ Warning:`
   - `FATAL`
   - `Starting AvalancheGo...` (and what happens after)
   - Exit codes or crash messages

### Option 2: SSH into Phala VM (If Available)

If you have SSH access to the Phala VM:

```bash
# Connect to Phala VM
ssh <your-phala-vm>

# Check Docker containers
docker ps -a | grep fuel-l1-node

# View container logs (replace CONTAINER_ID)
docker logs --tail 100 CONTAINER_ID

# Or follow logs in real-time
docker logs -f CONTAINER_ID
```

### Option 3: Check Container Status

In Phala Dashboard → Logs & Containers:
- Check **Container Status**: Running / Restarting / Exited / Error
- Look for **Exit Code**: Non-zero exit codes indicate crashes
- Check **Restart Count**: High count = restart loop

## Common Crash Causes

Based on the restart pattern (~10-15 seconds), likely causes:

1. **Entrypoint Script Fails**
   - Missing file/binary
   - Permission errors
   - Environment variable issues

2. **AvalancheGo Crashes**
   - Binary not found or wrong path
   - Configuration file errors
   - Port conflicts (but 9651 mapping was removed)

3. **Init Script Fails**
   - Network download failures (wget timeouts)
   - Directory creation failures
   - Permission issues

4. **Health Check Kills Container**
   - Health check failing too quickly
   - But start_period is 180s, so unlikely

## What the Logs Should Show

If container starts successfully, you should see:
```
==========================================
Starting FUEL L1 Blockchain Node
==========================================
Blockchain ID: 2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
Validator Owner: 0xA8B60e1E068806F38974a96229Bb6312d182a0fE
Network Mode: testnet
==========================================
✓ Avalanche CLI available: ...
Running testnet initialization...
...
Starting AvalancheGo...
Executing: /opt/avalanchego/avalanchego ...
```

If it crashes, you'll see where it stops or what error occurs.

## Share the Logs

Once you have the container logs, share:
1. The last 50-100 lines from container logs
2. Container status (Running/Restarting/Exited)
3. Exit code (if available)

This will help diagnose the exact crash reason.

