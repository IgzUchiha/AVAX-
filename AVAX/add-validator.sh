#!/bin/bash

# Add FUEL L1 Node as Validator
# This script adds your deployed node to the validator set

set -e

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Add FUEL L1 Node as Validator${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Configuration
PHALA_ENDPOINT="${PHALA_ENDPOINT:-https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network}"
VALIDATOR_OWNER="${VALIDATOR_OWNER:-0xA8B60e1E068806F38974a96229Bb6312d182a0fE}"
VALIDATOR_STAKE="${VALIDATOR_STAKE:-2000000000000000000}"  # 2 AVAX in wei
VALIDATOR_START_DELAY="${VALIDATOR_START_DELAY:-60}"  # Start in 60 seconds
VALIDATOR_DURATION="${VALIDATOR_DURATION:-2592000}"  # 30 days in seconds

# Prompt for Phala endpoint if not set
if [ -z "$PHALA_ENDPOINT" ] || [ "$PHALA_ENDPOINT" == "https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network" ]; then
    read -p "Enter your Phala endpoint (port 9650): " PHALA_ENDPOINT
fi

# Step 1: Get Node ID
echo -e "${BLUE}Step 1: Getting Node ID...${NC}"
NODE_ID_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeID","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" || echo "")

if [ -z "$NODE_ID_RESPONSE" ]; then
    echo -e "${RED}✗ Failed to connect to node${NC}"
    exit 1
fi

NODE_ID=$(echo "$NODE_ID_RESPONSE" | grep -o '"result":{"nodeID":"[^"]*' | cut -d'"' -f6)

if [ -z "$NODE_ID" ]; then
    echo -e "${RED}✗ Could not extract Node ID${NC}"
    echo "Response: $NODE_ID_RESPONSE"
    exit 1
fi

echo -e "${GREEN}✓ Node ID: ${NODE_ID}${NC}"

# Step 2: Get Network ID
echo -e "${BLUE}Step 2: Getting Network ID...${NC}"
NETWORK_ID_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" || echo "")

NETWORK_ID=$(echo "$NETWORK_ID_RESPONSE" | grep -o '"result":{"networkID":"[^"]*' | cut -d'"' -f6 || echo "5")

echo -e "${GREEN}✓ Network ID: ${NETWORK_ID}${NC}"

# Step 3: Check Bootstrap Status
echo -e "${BLUE}Step 3: Checking Bootstrap Status...${NC}"
BOOTSTRAP_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{"chain":"X"}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/info" || echo "")

BOOTSTRAPPED=$(echo "$BOOTSTRAP_RESPONSE" | grep -o '"result":{"isBootstrapped":true' || echo "")

if [ -z "$BOOTSTRAPPED" ]; then
    echo -e "${YELLOW}⚠ Node not yet bootstrapped. Waiting...${NC}"
    echo "Please wait for the node to bootstrap, then run this script again."
    exit 1
fi

echo -e "${GREEN}✓ Node is bootstrapped${NC}"

# Step 4: Calculate validator times
START_TIME=$(date -u +%s)
START_TIME=$((START_TIME + VALIDATOR_START_DELAY))
END_TIME=$((START_TIME + VALIDATOR_DURATION))

echo ""
echo -e "${BLUE}Step 4: Adding Validator...${NC}"
echo "  Node ID: ${NODE_ID}"
echo "  Owner: ${VALIDATOR_OWNER}"
echo "  Start Time: $(date -u -d "@${START_TIME}" +"%Y-%m-%d %H:%M:%S UTC")"
echo "  End Time: $(date -u -d "@${END_TIME}" +"%Y-%m-%d %H:%M:%S UTC")"
echo "  Stake: ${VALIDATOR_STAKE} wei ($(echo "scale=2; ${VALIDATOR_STAKE}/1000000000000000000" | bc) AVAX)"
echo ""

read -p "Continue with validator addition? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

# Step 5: Add Validator via Platform API
echo -e "${BLUE}Adding validator...${NC}"

ADD_VALIDATOR_RESPONSE=$(curl -s -k -X POST \
    --data "{
        \"jsonrpc\":\"2.0\",
        \"id\":1,
        \"method\":\"platform.addValidator\",
        \"params\":{
            \"nodeID\":\"${NODE_ID}\",
            \"startTime\":${START_TIME},
            \"endTime\":${END_TIME},
            \"weight\":2000000000000000000,
            \"rewardAddress\":\"${VALIDATOR_OWNER}\"
        }
    }" \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/bc/P" || echo "")

if echo "$ADD_VALIDATOR_RESPONSE" | grep -q '"result"'; then
    TX_ID=$(echo "$ADD_VALIDATOR_RESPONSE" | grep -o '"result":{"txID":"[^"]*' | cut -d'"' -f6 || echo "")
    if [ -n "$TX_ID" ]; then
        echo -e "${GREEN}✓ Validator added successfully!${NC}"
        echo "  Transaction ID: ${TX_ID}"
    else
        echo -e "${GREEN}✓ Validator addition initiated${NC}"
        echo "Response: $ADD_VALIDATOR_RESPONSE"
    fi
else
    echo -e "${YELLOW}⚠ Response: $ADD_VALIDATOR_RESPONSE${NC}"
    echo ""
    echo "Note: If you see an error, you may need to:"
    echo "  1. Ensure your validator owner has sufficient balance"
    echo "  2. Use Avalanche CLI with proper keystore"
    echo "  3. Check node is fully synced"
fi

# Step 6: Verify Validator Status
echo ""
echo -e "${BLUE}Step 5: Verifying Validator Status...${NC}"
sleep 5

VALIDATORS_RESPONSE=$(curl -s -k -X POST \
    --data '{"jsonrpc":"2.0","id":1,"method":"platform.getCurrentValidators","params":{}}' \
    -H 'Content-Type: application/json' \
    "$PHALA_ENDPOINT/ext/bc/P" || echo "")

if echo "$VALIDATORS_RESPONSE" | grep -q "$NODE_ID"; then
    echo -e "${GREEN}✓ Validator is in the current validator set!${NC}"
else
    echo -e "${YELLOW}⚠ Validator not yet in validator set (may take a few minutes)${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Validator Setup Complete${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Your validator details:"
echo "  Node ID: ${NODE_ID}"
echo "  Network ID: ${NETWORK_ID}"
echo "  Validator Owner: ${VALIDATOR_OWNER}"
echo "  Phala Endpoint: ${PHALA_ENDPOINT}"
echo ""
echo "Monitor validator status:"
echo "  curl -k -X POST --data '{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"platform.getCurrentValidators\",\"params\":{}}' -H 'Content-Type: application/json' ${PHALA_ENDPOINT}/ext/bc/P"

