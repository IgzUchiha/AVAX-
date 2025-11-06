#!/bin/bash

# Comprehensive Phala Node Diagnostics

PHALA_ENDPOINT="${1:-https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network}"
BLOCKCHAIN_ID="${BLOCKCHAIN_ID:-2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu}"

echo "=========================================="
echo "Phala Node Connection Diagnostics"
echo "=========================================="
echo "Endpoint: $PHALA_ENDPOINT"
echo "Blockchain ID: $BLOCKCHAIN_ID"
echo ""

# Test 1: Basic connectivity
echo "1. Testing basic connectivity..."
if curl -k -s --max-time 5 -o /dev/null -w "%{http_code}" "$PHALA_ENDPOINT" > /tmp/http_code.txt 2>&1; then
    HTTP_CODE=$(cat /tmp/http_code.txt)
    echo "   HTTP Status: $HTTP_CODE"
    if [ "$HTTP_CODE" != "000" ] && [ "$HTTP_CODE" != "" ]; then
        echo "   ✅ Endpoint is reachable"
    else
        echo "   ❌ Endpoint not reachable (timeout or connection refused)"
        echo "   → Check Phala dashboard: Container may be crashed or restarting"
    fi
else
    echo "   ❌ Connection timeout"
    echo "   → The node container on Phala may be down"
fi
rm -f /tmp/http_code.txt

echo ""

# Test 2: Node Info endpoint
echo "2. Testing /ext/info endpoint..."
INFO_RESPONSE=$(curl -k -s --max-time 10 -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" 2>&1)

if echo "$INFO_RESPONSE" | grep -q "result"; then
    VERSION=$(echo "$INFO_RESPONSE" | jq -r '.result.version // "unknown"' 2>/dev/null || \
              echo "$INFO_RESPONSE" | grep -o '"version":"[^"]*' | cut -d'"' -f4)
    echo "   ✅ Node responding!"
    echo "   Version: $VERSION"
else
    echo "   ❌ Node not responding"
    echo "   Response: $(echo "$INFO_RESPONSE" | head -3)"
    if echo "$INFO_RESPONSE" | grep -q "Empty reply\|Connection refused\|timeout"; then
        echo "   → Container is likely crashed or not running on Phala"
    fi
fi

echo ""

# Test 3: Blockchain RPC endpoint
echo "3. Testing blockchain RPC endpoint..."
BLOCKCHAIN_RPC="$PHALA_ENDPOINT/ext/bc/$BLOCKCHAIN_ID/rpc"
CHAIN_RESPONSE=$(curl -k -s --max-time 10 -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
    -H 'Content-Type: application/json' \
    "$BLOCKCHAIN_RPC" 2>&1)

if echo "$CHAIN_RESPONSE" | grep -q "result"; then
    CHAIN_ID=$(echo "$CHAIN_RESPONSE" | jq -r '.result // "unknown"' 2>/dev/null || \
               echo "$CHAIN_RESPONSE" | grep -o '"result":"[^"]*' | cut -d'"' -f4)
    echo "   ✅ Blockchain RPC responding!"
    echo "   Chain ID: $CHAIN_ID"
else
    echo "   ❌ Blockchain RPC not responding"
    echo "   Response: $(echo "$CHAIN_RESPONSE" | head -3)"
fi

echo ""

# Test 4: Oracle API status
echo "4. Checking local Oracle API..."
if curl -s http://localhost:5001/api/status > /dev/null 2>&1; then
    ORACLE_STATUS=$(curl -s http://localhost:5001/api/status | jq -r '.isConnected // false' 2>/dev/null || echo "unknown")
    echo "   ✅ Oracle API running on port 5001"
    echo "   Connection Status: $ORACLE_STATUS"
elif curl -s http://localhost:5002/api/status > /dev/null 2>&1; then
    ORACLE_STATUS=$(curl -s http://localhost:5002/api/status | jq -r '.isConnected // false' 2>/dev/null || echo "unknown")
    echo "   ✅ Oracle API running on port 5002"
    echo "   Connection Status: $ORACLE_STATUS"
else
    echo "   ⚠️  Oracle API not found on ports 5001/5002"
    echo "   → Start it with: ./start-oracle.sh"
fi

echo ""
echo "=========================================="
echo "Diagnostics Complete"
echo "=========================================="
echo ""
echo "If node is not responding:"
echo "  1. Check Phala Dashboard → Logs & Containers"
echo "  2. Verify container 'fuel-l1-node' is running"
echo "  3. Check container logs for errors"
echo "  4. If container keeps restarting, check:"
echo "     • Health check failures"
echo "     • Entrypoint script errors"
echo "     • AvalancheGo startup errors"
echo ""
echo "If endpoint changed, update:"
echo "  export BLOCKCHAIN_BASE_URL=<new-url>"
echo "  ./start-oracle.sh"
echo ""

