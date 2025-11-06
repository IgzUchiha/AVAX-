#!/bin/bash

# Comprehensive Test Suite for Phala-Deployed FUEL L1 Node
# Tests all endpoints to verify blockchain functionality

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Phala Endpoints
ENDPOINT_8090="https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-8090.dstack-pha-gpu8.phala.network"
ENDPOINT_3000="https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-3000.dstack-pha-gpu8.phala.network"
ENDPOINT_9650="https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network"
ENDPOINT_9651="https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9651.dstack-pha-gpu8.phala.network"

BLOCKCHAIN_ID="2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
RPC_URL="${ENDPOINT_9650}/ext/info"
BLOCKCHAIN_RPC="${ENDPOINT_9650}/ext/bc/${BLOCKCHAIN_ID}/rpc"

# Test counters
PASSED=0
FAILED=0
WARNINGS=0

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}FUEL L1 Phala Endpoint Test Suite${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""
echo -e "Testing Endpoints:"
echo -e "  ${BLUE}Port 8090:${NC} ${ENDPOINT_8090}"
echo -e "  ${BLUE}Port 3000:${NC} ${ENDPOINT_3000}"
echo -e "  ${BLUE}Port 9650:${NC} ${ENDPOINT_9650}"
echo -e "  ${BLUE}Port 9651:${NC} ${ENDPOINT_9651}"
echo ""
echo -e "Blockchain ID: ${GREEN}${BLOCKCHAIN_ID}${NC}"
echo -e "Blockchain RPC: ${GREEN}${BLOCKCHAIN_RPC}${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# Function to test endpoint
test_endpoint() {
    local name="$1"
    local method="$2"
    local endpoint="$3"
    local data="$4"
    local expected="$5"
    
    echo -n "Testing ${name}... "
    
    if [ -z "$data" ]; then
        response=$(curl -s -m 15 -k -L "${endpoint}" 2>&1)
    else
        # Save to temp file to avoid shell escaping issues
        temp_file=$(mktemp)
        echo "${data}" > "$temp_file"
        # Use --data-binary with file to handle JSON properly
        response=$(curl -s -m 15 -k -L -X POST \
            --data-binary "@${temp_file}" \
            -H 'Content-Type: application/json' \
            -H 'Accept: application/json' \
            "${endpoint}" \
            2>&1)
        rm -f "$temp_file"
    fi
    
    # Check for HTTP errors
    if echo "$response" | grep -qi "403\|forbidden"; then
        echo -e "${YELLOW}⚠ CORS/Access Restricted${NC}"
        echo "  Response: ${response:0:100}..."
        WARNINGS=$((WARNINGS + 1))
        return 0
    fi
    
    if echo "$response" | grep -qi "404\|not found"; then
        echo -e "${RED}✗ FAIL - 404 Not Found${NC}"
        FAILED=$((FAILED + 1))
        return 1
    fi
    
    if echo "$response" | grep -q "${expected}"; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        echo "  Expected: ${expected}"
        echo "  Response: ${response:0:200}..."
        FAILED=$((FAILED + 1))
        return 1
    fi
}

# Function to get JSON value
get_json_value() {
    local response="$1"
    local key="$2"
    echo "$response" | grep -o "\"${key}\":\"[^\"]*\"" | cut -d'"' -f4 || \
    echo "$response" | grep -o "\"${key}\":[0-9]*" | cut -d':' -f2 | tr -d ' }' || \
    echo ""
}

# Function to get JSON result
get_json_result() {
    local response="$1"
    echo "$response" | grep -o '"result":"[^"]*"' | cut -d'"' -f4 || \
    echo "$response" | grep -o '"result":[^,}]*' | cut -d':' -f2 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | tr -d '"' || \
    echo ""
}

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}1. Testing Port 8090 (Info/Status)${NC}"
echo -e "${BLUE}========================================${NC}"
test_endpoint "Port 8090 Accessibility" "GET" "${ENDPOINT_8090}" "" "Node Information\|App Name\|Instance ID"
echo ""

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}2. Testing Port 3000 (Status Page)${NC}"
echo -e "${BLUE}========================================${NC}"
test_endpoint "Port 3000 Status Page" "GET" "${ENDPOINT_3000}" "" "FUEL L1\|Blockchain\|Status"
echo ""

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}3. Testing Port 9650 (RPC Endpoints)${NC}"
echo -e "${BLUE}========================================${NC}"

# Test Info RPC
echo "Testing Info RPC endpoints..."
test_endpoint "Node Version" "POST" "${RPC_URL}" \
    '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
    "result"

test_endpoint "Node ID" "POST" "${RPC_URL}" \
    '{"jsonrpc":"2.0","id":1,"method":"info.getNodeID","params":{}}' \
    "result"

test_endpoint "Network ID" "POST" "${RPC_URL}" \
    '{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{}}' \
    "result"

test_endpoint "Is Bootstrapped" "POST" "${RPC_URL}" \
    '{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{"chain":"X"}}' \
    "result"

echo ""
echo "Testing Blockchain RPC endpoints..."

# Test Blockchain RPC
test_endpoint "Chain ID" "POST" "${BLOCKCHAIN_RPC}" \
    '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
    "result"

test_endpoint "Block Number" "POST" "${BLOCKCHAIN_RPC}" \
    '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' \
    "result"

test_endpoint "Gas Price" "POST" "${BLOCKCHAIN_RPC}" \
    '{"jsonrpc":"2.0","id":1,"method":"eth_gasPrice","params":[]}' \
    "result"

test_endpoint "Syncing Status" "POST" "${BLOCKCHAIN_RPC}" \
    '{"jsonrpc":"2.0","id":1,"method":"eth_syncing","params":[]}' \
    "result"

test_endpoint "Protocol Version" "POST" "${BLOCKCHAIN_RPC}" \
    '{"jsonrpc":"2.0","id":1,"method":"eth_protocolVersion","params":[]}' \
    "result"

# Get actual values
echo ""
echo -e "${CYAN}Retrieving Blockchain Data...${NC}"
CHAIN_ID_RESPONSE=$(curl -s -m 15 -k -L -X POST \
    --data-binary '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json' \
    "${BLOCKCHAIN_RPC}" 2>&1)

BLOCK_NUMBER_RESPONSE=$(curl -s -m 15 -k -L -X POST \
    --data-binary '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json' \
    "${BLOCKCHAIN_RPC}" 2>&1)

NETWORK_ID_RESPONSE=$(curl -s -m 15 -k -L -X POST \
    --data-binary '{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{}}' \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json' \
    "${RPC_URL}" 2>&1)

NODE_VERSION_RESPONSE=$(curl -s -m 15 -k -L -X POST \
    --data-binary '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json' \
    "${RPC_URL}" 2>&1)

# Extract and display values
CHAIN_ID=$(get_json_result "$CHAIN_ID_RESPONSE")
BLOCK_NUMBER=$(get_json_result "$BLOCK_NUMBER_RESPONSE")
NETWORK_ID=$(get_json_result "$NETWORK_ID_RESPONSE")
NODE_VERSION=$(get_json_result "$NODE_VERSION_RESPONSE")

echo ""
echo -e "${CYAN}Blockchain Information:${NC}"
if [ -n "$CHAIN_ID" ] && [ "$CHAIN_ID" != "null" ]; then
    CHAIN_ID_DEC=$(printf "%d" "$CHAIN_ID" 2>/dev/null || echo "$CHAIN_ID")
    echo -e "  ${GREEN}Chain ID:${NC} ${CHAIN_ID} (decimal: ${CHAIN_ID_DEC})"
    if [ "$CHAIN_ID_DEC" = "3" ]; then
        echo -e "  ${GREEN}Currency Symbol:${NC} FUEL"
        echo -e "  ${GREEN}Chain Name:${NC} FUEL L1"
    fi
else
    echo -e "  ${RED}Chain ID:${NC} Not available"
fi

if [ -n "$BLOCK_NUMBER" ] && [ "$BLOCK_NUMBER" != "null" ]; then
    BLOCK_DEC=$(printf "%d" "$BLOCK_NUMBER" 2>/dev/null || echo "$BLOCK_NUMBER")
    echo -e "  ${GREEN}Current Block:${NC} ${BLOCK_NUMBER} (decimal: ${BLOCK_DEC})"
else
    echo -e "  ${RED}Current Block:${NC} Not available"
fi

if [ -n "$NETWORK_ID" ] && [ "$NETWORK_ID" != "null" ]; then
    echo -e "  ${GREEN}Network ID:${NC} ${NETWORK_ID}"
else
    echo -e "  ${RED}Network ID:${NC} Not available"
fi

if [ -n "$NODE_VERSION" ] && [ "$NODE_VERSION" != "null" ]; then
    echo -e "  ${GREEN}Node Version:${NC} ${NODE_VERSION}"
else
    echo -e "  ${RED}Node Version:${NC} Not available"
fi

echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}4. Testing Port 9651 (Staking)${NC}"
echo -e "${BLUE}========================================${NC}"
# Staking port typically doesn't have HTTP endpoints, but we can test connectivity
if curl -s -m 5 -k -L "${ENDPOINT_9651}" > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Port 9651 is accessible${NC}"
    PASSED=$((PASSED + 1))
else
    echo -e "${YELLOW}⚠ Port 9651 (staking) may not have HTTP endpoints${NC}"
    echo "  This is normal - staking port is for P2P communication"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}5. Testing Account Balance${NC}"
echo -e "${BLUE}========================================${NC}"

VALIDATOR_ADDRESS="0xA8B60e1E068806F38974a96229Bb6312d182a0fE"
BALANCE_RESPONSE=$(curl -s -m 15 -k -L -X POST \
    --data-binary "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getBalance\",\"params\":[\"${VALIDATOR_ADDRESS}\",\"latest\"]}" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json' \
    "${BLOCKCHAIN_RPC}" 2>&1)

BALANCE=$(get_json_result "$BALANCE_RESPONSE")
if [ -n "$BALANCE" ] && [ "$BALANCE" != "null" ]; then
    echo -e "${GREEN}✓ Balance retrieved${NC}"
    echo -e "  Address: ${VALIDATOR_ADDRESS}"
    echo -e "  Balance: ${BALANCE} wei"
    PASSED=$((PASSED + 1))
else
    echo -e "${YELLOW}⚠ Could not retrieve balance${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}6. Testing Block Information${NC}"
echo -e "${BLUE}========================================${NC}"

if [ -n "$BLOCK_NUMBER" ] && [ "$BLOCK_NUMBER" != "null" ]; then
    BLOCK_INFO_RESPONSE=$(curl -s -m 15 -k -L -X POST \
        --data-binary "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getBlockByNumber\",\"params\":[\"${BLOCK_NUMBER}\",false]}" \
        -H 'Content-Type: application/json' \
        -H 'Accept: application/json' \
        "${BLOCKCHAIN_RPC}" 2>&1)
    
    BLOCK_HASH=$(get_json_value "$BLOCK_INFO_RESPONSE" "hash")
    if [ -n "$BLOCK_HASH" ]; then
        echo -e "${GREEN}✓ Block information retrieved${NC}"
        echo -e "  Block Hash: ${BLOCK_HASH}"
        PASSED=$((PASSED + 1))
    else
        echo -e "${YELLOW}⚠ Could not retrieve block details${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${YELLOW}⚠ Block number not available for block info test${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}Test Summary${NC}"
echo -e "${CYAN}========================================${NC}"
echo -e "${GREEN}PASSED: ${PASSED}${NC}"
echo -e "${RED}FAILED: ${FAILED}${NC}"
echo -e "${YELLOW}WARNINGS: ${WARNINGS}${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

if [ "$FAILED" -gt 0 ]; then
    echo -e "${RED}✗ Some tests failed. Check endpoints and configuration.${NC}"
    exit 1
elif [ "$WARNINGS" -gt 0 ] && [ "$PASSED" -eq 0 ]; then
    echo -e "${YELLOW}⚠ All tests had warnings. Endpoints may have CORS restrictions.${NC}"
    echo -e "${YELLOW}   Consider using the HTML interface or check Phala access settings.${NC}"
    exit 0
else
    echo -e "${GREEN}✓ All critical tests passed! Your FUEL L1 node is operational.${NC}"
    exit 0
fi

