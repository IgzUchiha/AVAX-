#!/bin/bash

# Verify Phala Node Deployment

PHALA_ENDPOINT="${1:-https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network}"

echo "=========================================="
echo "Verifying Phala Node Deployment"
echo "=========================================="
echo ""
echo "Endpoint: $PHALA_ENDPOINT"
echo ""

# Test 1: Node Version
echo "1. Checking node version..."
VERSION_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" 2>&1)

if echo "$VERSION_RESPONSE" | grep -q "result"; then
    VERSION=$(echo "$VERSION_RESPONSE" | grep -o '"version":"[^"]*' | cut -d'"' -f4)
    echo "   ✅ Node Version: $VERSION"
else
    echo "   ⚠️  Node not responding yet (may still be bootstrapping)"
    echo "   Response: $(echo "$VERSION_RESPONSE" | head -1)"
fi

echo ""

# Test 2: Node ID
echo "2. Getting Node ID..."
NODE_ID_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeID","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" 2>&1)

if echo "$NODE_ID_RESPONSE" | grep -q "result"; then
    NODE_ID=$(echo "$NODE_ID_RESPONSE" | grep -o '"nodeID":"[^"]*' | cut -d'"' -f4)
    echo "   ✅ Node ID: $NODE_ID"
else
    echo "   ⚠️  Could not get Node ID"
fi

echo ""

# Test 3: Network ID
echo "3. Getting Network ID..."
NETWORK_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" 2>&1)

if echo "$NETWORK_RESPONSE" | grep -q "result"; then
    NETWORK_ID=$(echo "$NETWORK_RESPONSE" | grep -o '"networkID":"[^"]*' | cut -d'"' -f4)
    echo "   ✅ Network ID: $NETWORK_ID"
else
    echo "   ⚠️  Could not get Network ID"
fi

echo ""

# Test 4: Bootstrap Status
echo "4. Checking bootstrap status..."
BOOTSTRAP_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{"chain":"X"}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" 2>&1)

if echo "$BOOTSTRAP_RESPONSE" | grep -q "isBootstrapped.*true"; then
    echo "   ✅ Node is bootstrapped!"
else
    echo "   ⚠️  Node is still bootstrapping (this is normal, wait 1-2 minutes)"
fi

echo ""

# Test 5: Blockchain RPC
echo "5. Testing Blockchain RPC..."
BLOCKCHAIN_ID="2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
CHAIN_ID_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/bc/$BLOCKCHAIN_ID/rpc" 2>&1)

if echo "$CHAIN_ID_RESPONSE" | grep -q "result"; then
    CHAIN_ID=$(echo "$CHAIN_ID_RESPONSE" | grep -o '"result":"[^"]*' | cut -d'"' -f4)
    echo "   ✅ Chain ID: $CHAIN_ID"
else
    echo "   ⚠️  Blockchain RPC not ready yet"
fi

echo ""
echo "=========================================="
echo "Verification Complete"
echo "=========================================="
echo ""
echo "If all checks pass, your node is ready!"
echo ""
echo "Next steps:"
echo "  1. Add validator: ./add-validator.sh"
echo "  2. Check Oracle dashboard: http://localhost:5001"
echo ""

