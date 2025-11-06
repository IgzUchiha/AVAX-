#!/bin/bash
# Don't exit on errors - let's see what happens
set +e

# Testnet initialization script for FUEL L1
# This script sets up the Avalanche testnet configuration on first boot

echo "=========================================="
echo "FUEL L1 Testnet Initialization"
echo "=========================================="

# Configuration from environment variables
NETWORK_MODE="${NETWORK_MODE:-testnet}"  # testnet, local, or mainnet
CHAIN_NAME="${CHAIN_NAME:-fuel-l1}"
SUBNET_EVM_VERSION="${SUBNET_EVM_VERSION:-v0.6.8}"
INIT_FLAG="/root/.avalanchego/.initialized"

# If already initialized, skip
if [ -f "$INIT_FLAG" ]; then
    echo "✓ Testnet already initialized"
    exit 0
fi

echo "Network Mode: ${NETWORK_MODE}"
echo "Chain Name: ${CHAIN_NAME}"
echo "Blockchain ID: ${BLOCKCHAIN_ID}"
echo ""

# Create necessary directories
mkdir -p /root/.avalanchego/configs/chains
mkdir -p /root/.avalanchego/configs/subnets
mkdir -p /root/.avalanchego/plugins
mkdir -p /root/.avalanche-cli

case "$NETWORK_MODE" in
    "testnet"|"fuji")
        echo "Configuring for Avalanche Fuji Testnet..."
        
        # Download Subnet-EVM plugin if custom chain
        if [ -n "$BLOCKCHAIN_ID" ] && [ "$BLOCKCHAIN_ID" != "C" ]; then
            echo "Setting up Subnet-EVM plugin..."
            
            # Download subnet-evm binary
            SUBNET_EVM_URL="https://github.com/ava-labs/subnet-evm/releases/download/${SUBNET_EVM_VERSION}/subnet-evm_${SUBNET_EVM_VERSION#v}_linux_amd64.tar.gz"
            wget -q "$SUBNET_EVM_URL" -O /tmp/subnet-evm.tar.gz || {
                echo "⚠ Warning: Could not download subnet-evm, using existing configuration"
            }
            
            if [ -f /tmp/subnet-evm.tar.gz ]; then
                tar -xzf /tmp/subnet-evm.tar.gz -C /tmp/
                
                # Create plugin with blockchain ID as name
                if [ -f /tmp/subnet-evm ]; then
                    cp /tmp/subnet-evm "/root/.avalanchego/plugins/${BLOCKCHAIN_ID}"
                    chmod +x "/root/.avalanchego/plugins/${BLOCKCHAIN_ID}"
                    echo "✓ Subnet-EVM plugin installed"
                fi
                
                rm -f /tmp/subnet-evm.tar.gz /tmp/subnet-evm
            fi
        fi
        
        # Configure chain-specific settings
        if [ -f "/root/.avalanchego/configs/chains/${BLOCKCHAIN_ID}/config.json" ]; then
            echo "✓ Chain configuration already present"
        else
            echo "Setting up chain configuration..."
            mkdir -p "/root/.avalanchego/configs/chains/${BLOCKCHAIN_ID}"
            
            # Create default chain config if not exists
            cat > "/root/.avalanchego/configs/chains/${BLOCKCHAIN_ID}/config.json" <<EOF
{
  "snowman-api-enabled": false,
  "coreth-admin-api-enabled": false,
  "eth-apis": [
    "eth",
    "eth-filter",
    "net",
    "web3",
    "internal-eth",
    "internal-blockchain",
    "internal-transaction"
  ],
  "rpc-gas-cap": 50000000,
  "rpc-tx-fee-cap": 100,
  "local-txs-enabled": true,
  "api-max-duration": 30000000000,
  "allow-unfinalized-queries": true,
  "allow-unprotected-txs": true,
  "log-level": "info",
  "metrics-enabled": true
}
EOF
            echo "✓ Chain configuration created"
        fi
        
        # Set network ID for Fuji testnet
        export AVAX_NETWORK_ID=5
        # Bootstrap IPs/IDs - don't fail if wget fails
        BOOTSTRAP_IPS_TMP=$(wget -qO- --timeout=5 https://raw.githubusercontent.com/ava-labs/avalanche-docs/master/docs/configs-flags/bootstrap-ips-fuji.txt 2>/dev/null | head -5 | tr '\n' ',' || echo "")
        BOOTSTRAP_IDS_TMP=$(wget -qO- --timeout=5 https://raw.githubusercontent.com/ava-labs/avalanche-docs/master/docs/configs-flags/bootstrap-ids-fuji.txt 2>/dev/null | head -5 | tr '\n' ',' || echo "")
        export BOOTSTRAP_IPS="${BOOTSTRAP_IPS_TMP}"
        export BOOTSTRAP_IDS="${BOOTSTRAP_IDS_TMP}"
        if [ -z "$BOOTSTRAP_IPS" ]; then
            echo "⚠ Warning: Could not fetch bootstrap IPs, continuing without them"
        fi
        
        echo "✓ Fuji Testnet configuration complete"
        ;;
        
    "local")
        echo "Configuring for Local Network..."
        
        # Local network setup
        export AVAX_NETWORK_ID=1337
        export BOOTSTRAP_IPS=""
        export BOOTSTRAP_IDS=""
        
        # For local testing, we'll create a minimal subnet setup
        echo "Setting up local subnet..."
        
        # Download subnet-evm for local use
        SUBNET_EVM_URL="https://github.com/ava-labs/subnet-evm/releases/download/${SUBNET_EVM_VERSION}/subnet-evm_${SUBNET_EVM_VERSION#v}_linux_amd64.tar.gz"
        wget -q "$SUBNET_EVM_URL" -O /tmp/subnet-evm.tar.gz || {
            echo "⚠ Warning: Could not download subnet-evm"
        }
        
        if [ -f /tmp/subnet-evm.tar.gz ]; then
            tar -xzf /tmp/subnet-evm.tar.gz -C /tmp/
            if [ -f /tmp/subnet-evm ]; then
                cp /tmp/subnet-evm "/root/.avalanchego/plugins/${BLOCKCHAIN_ID}"
                chmod +x "/root/.avalanchego/plugins/${BLOCKCHAIN_ID}"
                echo "✓ Subnet-EVM plugin installed for local network"
            fi
            rm -f /tmp/subnet-evm.tar.gz /tmp/subnet-evm
        fi
        
        echo "✓ Local network configuration complete"
        ;;
        
    "mainnet")
        echo "Configuring for Avalanche Mainnet..."
        
        # Mainnet setup
        export AVAX_NETWORK_ID=1
        # Bootstrap IPs/IDs - don't fail if wget fails
        BOOTSTRAP_IPS_TMP=$(wget -qO- --timeout=5 https://raw.githubusercontent.com/ava-labs/avalanche-docs/master/docs/configs-flags/bootstrap-ips-mainnet.txt 2>/dev/null | head -5 | tr '\n' ',' || echo "")
        BOOTSTRAP_IDS_TMP=$(wget -qO- --timeout=5 https://raw.githubusercontent.com/ava-labs/avalanche-docs/master/docs/configs-flags/bootstrap-ids-mainnet.txt 2>/dev/null | head -5 | tr '\n' ',' || echo "")
        export BOOTSTRAP_IPS="${BOOTSTRAP_IPS_TMP}"
        export BOOTSTRAP_IDS="${BOOTSTRAP_IDS_TMP}"
        if [ -z "$BOOTSTRAP_IPS" ]; then
            echo "⚠ Warning: Could not fetch bootstrap IPs, continuing without them"
        fi
        
        echo "✓ Mainnet configuration complete"
        ;;
        
    *)
        echo "✗ Unknown network mode: ${NETWORK_MODE}"
        exit 1
        ;;
esac

# Create node configuration
cat > /root/.avalanchego/configs/node.json <<EOF
{
  "network-id": ${AVAX_NETWORK_ID:-1337},
  "log-level": "${LOG_LEVEL:-info}",
  "log-display-level": "${LOG_LEVEL:-info}",
  "http-host": "0.0.0.0",
  "http-port": 9650,
  "staking-port": 9651,
  "public-ip": "",
  "health-check-frequency": "30s",
  "api-admin-enabled": true,
  "api-ipcs-enabled": true,
  "api-keystore-enabled": true,
  "api-metrics-enabled": true,
  "api-health-enabled": true,
  "api-info-enabled": true,
  "index-enabled": true,
  "db-type": "leveldb",
  "db-dir": "/root/.avalanchego/db",
  "chain-config-dir": "/root/.avalanchego/configs/chains",
  "subnet-config-dir": "/root/.avalanchego/configs/subnets",
  "plugin-dir": "/root/.avalanchego/plugins"
}
EOF

echo "✓ Node configuration created"

# Export configuration for entrypoint
cat > /root/.avalanchego/.env <<EOF
AVAX_NETWORK_ID=${AVAX_NETWORK_ID}
BOOTSTRAP_IPS=${BOOTSTRAP_IPS:-}
BOOTSTRAP_IDS=${BOOTSTRAP_IDS:-}
NETWORK_MODE=${NETWORK_MODE}
EOF

# Mark as initialized
touch "$INIT_FLAG"

echo ""
echo "=========================================="
echo "✓ Testnet Initialization Complete"
echo "=========================================="
echo "Network ID: ${AVAX_NETWORK_ID}"
echo "Mode: ${NETWORK_MODE}"
echo "Blockchain ID: ${BLOCKCHAIN_ID}"
echo "Ready to start node..."
echo ""


