#!/bin/bash

# Health check script for FUEL L1 node

RPC_URL="http://127.0.0.1:9650"
BLOCKCHAIN_ID="${BLOCKCHAIN_ID:-2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu}"

# Function to check if service is responding
check_rpc() {
    response=$(curl -s -X POST \
        --data '{
            "jsonrpc":"2.0",
            "id"     :1,
            "method" :"info.isBootstrapped",
            "params": {
                "chain":"X"
            }
        }' \
        -H 'content-type:application/json;' \
        ${RPC_URL}/ext/info 2>&1)
    
    if [ $? -eq 0 ] && echo "$response" | grep -q "result"; then
        return 0
    else
        return 1
    fi
}

# Function to check blockchain health
check_blockchain() {
    response=$(curl -s -X POST \
        --data '{
            "jsonrpc":"2.0",
            "id"     :1,
            "method" :"eth_blockNumber",
            "params" :[]
        }' \
        -H 'content-type:application/json;' \
        ${RPC_URL}/ext/bc/${BLOCKCHAIN_ID}/rpc 2>&1)
    
    if [ $? -eq 0 ] && echo "$response" | grep -q "result"; then
        return 0
    else
        return 1
    fi
}

# Main health check logic
echo "Running health checks..."

# Check 1: RPC endpoint is responding
if ! check_rpc; then
    echo "❌ Health check failed: RPC endpoint not responding"
    exit 1
fi
echo "✓ RPC endpoint is healthy"

# Check 2: Blockchain endpoint is responding
if ! check_blockchain; then
    echo "⚠ Warning: Blockchain endpoint not fully ready (may be syncing)"
    # Don't fail during initial startup
    if [ -f /tmp/node_started ]; then
        exit 1
    fi
fi
echo "✓ Blockchain endpoint is healthy"

# Check 3: tappd socket availability (optional)
if [ -S "/var/run/tappd.sock" ]; then
    echo "✓ Phala tappd socket available"
else
    echo "⚠ Phala tappd socket not available (optional)"
fi

# Mark node as started
touch /tmp/node_started

echo "✅ All health checks passed"
exit 0

