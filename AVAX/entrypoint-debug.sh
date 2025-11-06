#!/bin/bash
# Debug version - don't exit on error immediately
set +e  # Don't exit on error - let's see what fails

echo "=========================================="
echo "Starting FUEL L1 Blockchain Node (DEBUG)"
echo "=========================================="
echo "Blockchain ID: $BLOCKCHAIN_ID"
echo "Validator Owner: $VALIDATOR_OWNER"
echo "Network Mode: ${NETWORK_MODE:-testnet}"
echo "=========================================="

# Check if AvalancheGo binary exists
echo "Checking AvalancheGo binary..."
if [ -f "/opt/avalanchego/avalanchego" ]; then
    echo "✓ AvalancheGo binary found"
    /opt/avalanchego/avalanchego --version || echo "⚠ Binary exists but --version failed"
else
    echo "❌ ERROR: AvalancheGo binary NOT FOUND at /opt/avalanchego/avalanchego"
    echo "Listing /opt/avalanchego:"
    ls -la /opt/avalanchego/ || echo "Directory doesn't exist"
    exit 1
fi

# Initialize testnet on first boot
echo ""
echo "Running testnet initialization..."
if [ -f "/usr/local/bin/init-testnet.sh" ]; then
    /usr/local/bin/init-testnet.sh
    INIT_EXIT=$?
    if [ $INIT_EXIT -ne 0 ]; then
        echo "⚠ Warning: init-testnet.sh exited with code $INIT_EXIT"
    else
        echo "✓ Testnet initialization completed"
    fi
else
    echo "⚠ Warning: init-testnet.sh not found, skipping"
fi

# Load environment configuration
if [ -f /root/.avalanchego/.env ]; then
    source /root/.avalanchego/.env
    echo "✓ Configuration loaded"
else
    echo "⚠ No .env file found"
fi

# Check if tappd socket is available
if [ -S "/var/run/tappd.sock" ]; then
    echo "✓ Phala tappd socket detected"
    export TAPPD_AVAILABLE=true
else
    echo "⚠ Phala tappd socket not found (optional)"
    export TAPPD_AVAILABLE=false
fi

# Build AvalancheGo command with proper network configuration
AVALANCHE_CMD="/opt/avalanchego/avalanchego"
AVALANCHE_ARGS=(
    "--network-id=${AVAX_NETWORK_ID:-1337}"
    "--http-host=0.0.0.0"
    "--http-port=9650"
    "--staking-port=9651"
    "--public-ip-resolution-service=opendns"
    "--log-level=${LOG_LEVEL:-info}"
    "--log-display-level=${LOG_LEVEL:-info}"
    "--db-dir=/root/.avalanchego/db"
    "--chain-config-dir=/root/.avalanchego/configs/chains"
    "--subnet-config-dir=/root/.avalanchego/configs/subnets"
    "--plugin-dir=/root/.avalanchego/plugins"
    "--api-admin-enabled=true"
    "--api-keystore-enabled=true"
    "--api-metrics-enabled=true"
    "--index-enabled=true"
    "--http-allowed-hosts=*"
)

# Add bootstrap configuration if available
if [ -n "$BOOTSTRAP_IPS" ]; then
    AVALANCHE_ARGS+=("--bootstrap-ips=$BOOTSTRAP_IPS")
    echo "✓ Bootstrap IPs configured"
fi

if [ -n "$BOOTSTRAP_IDS" ]; then
    AVALANCHE_ARGS+=("--bootstrap-ids=$BOOTSTRAP_IDS")
    echo "✓ Bootstrap IDs configured"
fi

# Track chain configuration
if [ -n "$BLOCKCHAIN_ID" ] && [ "$BLOCKCHAIN_ID" != "C" ]; then
    echo "✓ Custom blockchain configured: $BLOCKCHAIN_ID"
    if [ -f "/root/.avalanchego/plugins/${BLOCKCHAIN_ID}" ]; then
        echo "✓ Subnet-EVM plugin found"
    else
        echo "⚠ Warning: Subnet-EVM plugin not found for blockchain $BLOCKCHAIN_ID"
    fi
fi

echo ""
echo "Starting AvalancheGo..."
echo "Network ID: ${AVAX_NETWORK_ID:-1337}"
echo "Mode: ${NETWORK_MODE:-testnet}"
echo "Command: $AVALANCHE_CMD"
echo "Args: ${AVALANCHE_ARGS[*]}"
echo "=========================================="
echo ""

# Start status server in background
echo "Starting status server on port 3000..."
if command -v python3 &> /dev/null; then
    python3 /usr/local/bin/status-server.py > /tmp/status-server.log 2>&1 &
    STATUS_SERVER_PID=$!
    echo "✓ Status server started (PID: $STATUS_SERVER_PID)"
else
    echo "⚠ Python3 not found, skipping status server"
fi

# Function to cleanup on exit
cleanup() {
    echo "Shutting down..."
    [ ! -z "$STATUS_SERVER_PID" ] && kill $STATUS_SERVER_PID 2>/dev/null
    exit 0
}
trap cleanup SIGTERM SIGINT

# Start AvalancheGo (this blocks)
echo "Executing AvalancheGo..."
exec "$AVALANCHE_CMD" "${AVALANCHE_ARGS[@]}"

