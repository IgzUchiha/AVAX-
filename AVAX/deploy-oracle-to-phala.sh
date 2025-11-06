#!/bin/bash

# Deploy Oracle API to Phala alongside FUEL L1 Node
# Creates a combined docker-compose.yaml with both services

set -e

echo "=========================================="
echo "Oracle API + FUEL L1 Node for Phala"
echo "=========================================="
echo ""

DOCKER_USERNAME="${DOCKER_USERNAME:-igz369}"
BLOCKCHAIN_ID="2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
VALIDATOR_OWNER="0xA8B60e1E068806F38974a96229Bb6312d182a0fE"

# Create docker-compose.yaml for Phala with Oracle API
cat > docker-compose-phala-oracle.yaml <<EOF
services:
  fuel-l1-node:
    image: ${DOCKER_USERNAME}/fuel-l1-node:latest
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

  oracle-api:
    build:
      context: .
      dockerfile: Dockerfile.oracle
    platform: linux/amd64
    container_name: oracle-api
    ports:
      - "5001:5001"
    volumes:
      - ./oracle-dashboard.html:/app/oracle-dashboard.html:ro
    environment:
      - BLOCKCHAIN_BASE_URL=http://fuel-l1-node:9650
      - BLOCKCHAIN_ID=${BLOCKCHAIN_ID}
      - PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE
      - ORACLE_PORT=5001
    depends_on:
      fuel-l1-node:
        condition: service_healthy
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:5001/api/status"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 30s

volumes:
  fuel-data:
    driver: local
EOF

echo "✅ Created docker-compose-phala-oracle.yaml"
echo ""
echo "This includes:"
echo "  • FUEL L1 Node (from DockerHub)"
echo "  • Oracle API (built from Dockerfile.oracle)"
echo ""
echo "Upload this file to Phala dashboard!"

