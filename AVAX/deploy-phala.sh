#!/bin/bash

# Phala Deployment Script for FUEL L1 Node
# Deploys node, joins network, sets up validator, and starts Oracle API

set -e

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}FUEL L1 Phala Deployment${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Configuration
DOCKER_USERNAME="${DOCKER_USERNAME:-igz369}"
IMAGE_NAME="${DOCKER_USERNAME}/fuel-l1-node:latest"
BLOCKCHAIN_ID="2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
VALIDATOR_OWNER="0xA8B60e1E068806F38974a96229Bb6312d182a0fE"

echo -e "${GREEN}Deployment Configuration:${NC}"
echo "  Docker Image: ${IMAGE_NAME}"
echo "  Blockchain ID: ${BLOCKCHAIN_ID}"
echo "  Validator Owner: ${VALIDATOR_OWNER}"
echo ""

# Step 1: Build and push to DockerHub
echo -e "${BLUE}Step 1: Building and pushing to DockerHub...${NC}"
read -p "Build and push to DockerHub? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    ./build-dockerhub.sh
    echo -e "${GREEN}✓ Image pushed to DockerHub${NC}"
else
    echo -e "${YELLOW}⚠ Skipping DockerHub push${NC}"
fi

echo ""
echo -e "${BLUE}Step 2: Phala docker-compose.yaml${NC}"
echo "Your Phala docker-compose.yaml should be:"
echo ""
cat <<EOF
services:
  fuel-l1-node:
    image: ${IMAGE_NAME}
    platform: linux/amd64
    container_name: fuel-l1-node
    ports:
      - "9650:9650"
      - "9651:9651"
      - "3000:3000"
    volumes:
      - /var/run/tappd.sock:/var/run/tappd.sock
      - fuel-data:/root/.avalanchego
    environment:
      - BLOCKCHAIN_ID=${BLOCKCHAIN_ID}
      - VALIDATOR_OWNER=${VALIDATOR_OWNER}
      - PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE
      - NETWORK_MODE=testnet
      - CHAIN_NAME=fuel-l1
      - LOG_LEVEL=info
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "/usr/local/bin/healthcheck.sh"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 60s

volumes:
  fuel-data:
    driver: local
EOF

echo ""
echo -e "${YELLOW}⚠ Copy this docker-compose.yaml to your Phala dashboard${NC}"
echo ""

# Step 3: Validator setup info
echo -e "${BLUE}Step 3: Validator Setup${NC}"
echo "After deployment, the node will:"
echo "  1. Join the Avalanche network automatically"
echo "  2. Bootstrap to your blockchain"
echo "  3. Be ready for validator operations"
echo ""
echo "To add as validator, use Avalanche CLI or API:"
echo "  (See VALIDATOR_SETUP.md for details)"
echo ""

# Step 4: Oracle API deployment
echo -e "${BLUE}Step 4: Oracle API Deployment${NC}"
echo "You have two options:"
echo ""
echo "Option A: Deploy Oracle API to Phala (Recommended)"
echo "  - Runs inside Phala network"
echo "  - Can access RPC endpoints directly"
echo "  - No 403 errors"
echo ""
echo "Option B: Run Oracle API locally"
echo "  - Connect to Phala endpoints"
echo "  - May have 403 restrictions"
echo ""

read -p "Deploy Oracle API to Phala? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${GREEN}✓ Oracle API will be included in Phala deployment${NC}"
    echo "  See: deploy-oracle-to-phala.sh"
else
    echo -e "${YELLOW}⚠ Run Oracle API locally: ./start-oracle.sh${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment Guide Complete${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Next steps:"
echo "  1. Copy docker-compose.yaml to Phala"
echo "  2. Deploy on Phala dashboard"
echo "  3. Wait for node to bootstrap"
echo "  4. Set up validator (see VALIDATOR_SETUP.md)"
echo "  5. Deploy Oracle API (see deploy-oracle-to-phala.sh)"

