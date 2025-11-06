#!/bin/bash

# Real-time HTML Updater for FUEL L1 Blockchain API
# This script fetches blockchain data and updates the HTML file in real-time
# Run this script while viewing the HTML file for live updates

set -e

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Phala Node Endpoints
BASE_URL="${BASE_URL:-https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network}"
BLOCKCHAIN_ID="2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
RPC_URL="${BASE_URL}/ext/info"
BLOCKCHAIN_RPC="${BASE_URL}/ext/bc/${BLOCKCHAIN_ID}/rpc"
HTML_FILE="${HTML_FILE:-blockchain-api.html}"

# Update interval (seconds)
UPDATE_INTERVAL="${UPDATE_INTERVAL:-5}"

# Check if HTML file exists
if [ ! -f "$HTML_FILE" ]; then
    echo -e "${RED}Error: HTML file not found: $HTML_FILE${NC}"
    exit 1
fi

# Create backup
cp "$HTML_FILE" "${HTML_FILE}.backup"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}FUEL L1 Real-time HTML Updater${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "HTML File: ${GREEN}$HTML_FILE${NC}"
echo -e "Update Interval: ${GREEN}${UPDATE_INTERVAL}s${NC}"
echo -e "Blockchain RPC: ${GREEN}$BLOCKCHAIN_RPC${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop${NC}"
echo ""

# Function to fetch data via RPC
fetch_rpc() {
    local endpoint="$1"
    local method="$2"
    local params="$3"
    
    local response=$(curl -s -m 10 -k -L -X POST \
        -H 'Content-Type: application/json' \
        -H 'Accept: application/json' \
        --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"${method}\",\"params\":${params}}" \
        "${endpoint}" 2>&1)
    
    # Check for errors in response
    if echo "$response" | grep -q '"error"'; then
        echo "null"
        return 1
    fi
    
    # Use jq if available for better parsing
    if command -v jq >/dev/null 2>&1; then
        local result=$(echo "$response" | jq -r '.result // "null"' 2>/dev/null)
        echo "${result:-null}"
    else
        # Fallback to grep/sed parsing
        local result=$(echo "$response" | grep -o '"result":"[^"]*"' | cut -d'"' -f4)
        if [ -z "$result" ] || [ "$result" = "null" ]; then
            result=$(echo "$response" | grep -o '"result":[^,}]*' | cut -d':' -f2 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | tr -d '"')
        fi
        echo "${result:-null}"
    fi
}

# Function to fetch blockchain data
fetch_blockchain_data() {
    local chain_id=$(fetch_rpc "$BLOCKCHAIN_RPC" "eth_chainId" "[]")
    local block_number=$(fetch_rpc "$BLOCKCHAIN_RPC" "eth_blockNumber" "[]")
    local gas_price=$(fetch_rpc "$BLOCKCHAIN_RPC" "eth_gasPrice" "[]")
    local node_version=$(fetch_rpc "$RPC_URL" "info.getNodeVersion" "{}")
    local network_id=$(fetch_rpc "$RPC_URL" "info.getNetworkID" "{}")
    local node_id=$(fetch_rpc "$RPC_URL" "info.getNodeID" "{}")
    
    # Get block info
    local block_info=$(curl -s -m 10 -k -L -X POST \
        -H 'Content-Type: application/json' \
        -H 'Accept: application/json' \
        --data '{"jsonrpc":"2.0","id":1,"method":"eth_getBlockByNumber","params":["latest",false]}' \
        "${BLOCKCHAIN_RPC}" 2>&1)
    
    local block_timestamp=$(echo "$block_info" | grep -o '"timestamp":"[^"]*"' | cut -d'"' -f4 || echo "")
    local tx_count=$(echo "$block_info" | grep -o '"transactions":\[[^]]*\]' | grep -o ',' | wc -l | tr -d ' ')
    
    # Convert hex to decimal for display
    local block_number_dec=""
    if [ -n "$block_number" ] && [ "$block_number" != "null" ] && [ "$block_number" != "" ]; then
        # Remove 0x prefix if present
        local block_hex=$(echo "$block_number" | sed 's/^0x//')
        # Convert hex to decimal
        block_number_dec=$(printf "%d" "0x${block_hex}" 2>/dev/null || echo "$block_number")
    fi
    
    local chain_id_dec=""
    if [ -n "$chain_id" ] && [ "$chain_id" != "null" ] && [ "$chain_id" != "" ]; then
        # Remove 0x prefix if present
        local chain_hex=$(echo "$chain_id" | sed 's/^0x//')
        # Convert hex to decimal
        chain_id_dec=$(printf "%d" "0x${chain_hex}" 2>/dev/null || echo "$chain_id")
    fi
    
    # Check connection status
    local is_connected="false"
    if [ -n "$chain_id" ] && [ "$chain_id" != "null" ] && [ "$chain_id" != "" ]; then
        is_connected="true"
    fi
    
    # Export variables
    export CHAIN_ID="${chain_id:-null}"
    export CHAIN_ID_DEC="${chain_id_dec:-N/A}"
    export BLOCK_NUMBER="${block_number:-null}"
    export BLOCK_NUMBER_DEC="${block_number_dec:-N/A}"
    export GAS_PRICE="${gas_price:-null}"
    export NODE_VERSION="${node_version:-N/A}"
    export NETWORK_ID="${network_id:-N/A}"
    export NODE_ID="${node_id:-N/A}"
    export BLOCK_TIMESTAMP="${block_timestamp:-N/A}"
    export TX_COUNT="${tx_count:-0}"
    export IS_CONNECTED="${is_connected}"
    export LAST_UPDATE=$(date '+%Y-%m-%d %H:%M:%S')
}

# Function to create JSON data file
create_json_data() {
    local json_file="${HTML_FILE%.html}.data.json"
    cat > "$json_file" <<EOF
{
  "chainId": "${CHAIN_ID}",
  "chainIdDec": "${CHAIN_ID_DEC}",
  "blockNumber": "${BLOCK_NUMBER}",
  "blockNumberDec": "${BLOCK_NUMBER_DEC}",
  "gasPrice": "${GAS_PRICE}",
  "nodeVersion": "${NODE_VERSION}",
  "networkId": "${NETWORK_ID}",
  "nodeId": "${NODE_ID}",
  "blockTimestamp": "${BLOCK_TIMESTAMP}",
  "txCount": "${TX_COUNT}",
  "isConnected": ${IS_CONNECTED},
  "lastUpdate": "${LAST_UPDATE}"
}
EOF
    echo "  JSON data saved to: $json_file"
}

# Function to update HTML file
update_html() {
    local temp_file=$(mktemp)
    
    # Use sed/awk to inject JavaScript variables before the closing </script> tag
    # We'll inject a script tag with the latest data
    
    # First, remove any existing injected data
    awk '
    /<!-- INJECTED_DATA_START -->/,/<!-- INJECTED_DATA_END -->/ { next }
    { print }
    ' "$HTML_FILE" > "$temp_file" 2>/dev/null || cp "$HTML_FILE" "$temp_file"
    
    # Create the injection script
    local inject_script="<!-- INJECTED_DATA_START -->
    <script>
    // Real-time data injected by update-html-realtime.sh
    // Last update: ${LAST_UPDATE}
    window.BLOCKCHAIN_DATA = {
        chainId: '${CHAIN_ID}',
        chainIdDec: '${CHAIN_ID_DEC}',
        blockNumber: '${BLOCK_NUMBER}',
        blockNumberDec: '${BLOCK_NUMBER_DEC}',
        gasPrice: '${GAS_PRICE}',
        nodeVersion: '${NODE_VERSION}',
        networkId: '${NETWORK_ID}',
        nodeId: '${NODE_ID}',
        blockTimestamp: '${BLOCK_TIMESTAMP}',
        txCount: '${TX_COUNT}',
        isConnected: ${IS_CONNECTED},
        lastUpdate: '${LAST_UPDATE}'
    };
    
    // Auto-update UI on load
    if (window.BLOCKCHAIN_DATA.isConnected) {
        document.getElementById('statusDot').className = 'status-indicator online';
        document.getElementById('statusText').textContent = 'Connected';
        document.getElementById('networkStatus').textContent = 'Online';
    } else {
        document.getElementById('statusDot').className = 'status-indicator offline';
        document.getElementById('statusText').textContent = 'Disconnected';
        document.getElementById('networkStatus').textContent = 'Offline';
    }
    
    // Update overview fields
    if (window.BLOCKCHAIN_DATA.chainId && window.BLOCKCHAIN_DATA.chainId !== 'null') {
        document.getElementById('chainId').textContent = window.BLOCKCHAIN_DATA.chainIdDec || window.BLOCKCHAIN_DATA.chainId;
    }
    if (window.BLOCKCHAIN_DATA.blockNumber && window.BLOCKCHAIN_DATA.blockNumber !== 'null') {
        document.getElementById('currentBlock').textContent = window.BLOCKCHAIN_DATA.blockNumberDec || window.BLOCKCHAIN_DATA.blockNumber;
    }
    if (window.BLOCKCHAIN_DATA.gasPrice && window.BLOCKCHAIN_DATA.gasPrice !== 'null') {
        document.getElementById('gasPrice').textContent = window.BLOCKCHAIN_DATA.gasPrice;
    }
    if (window.BLOCKCHAIN_DATA.nodeVersion && window.BLOCKCHAIN_DATA.nodeVersion !== 'N/A') {
        document.getElementById('nodeVersion').textContent = window.BLOCKCHAIN_DATA.nodeVersion;
    }
    if (window.BLOCKCHAIN_DATA.networkId && window.BLOCKCHAIN_DATA.networkId !== 'N/A') {
        document.getElementById('networkId').textContent = window.BLOCKCHAIN_DATA.networkId;
    }
    </script>
    <!-- INJECTED_DATA_END -->"
    
    # Insert before the last closing </script> tag (before </body>)
    # Find the last </script> tag before </body>
    if grep -q "<!-- INJECTED_DATA_START -->" "$temp_file"; then
        # Already has injection, remove old one first
        awk '/<!-- INJECTED_DATA_START -->/,/<!-- INJECTED_DATA_END -->/ { next } { print }' "$temp_file" > "${temp_file}.clean"
        mv "${temp_file}.clean" "$temp_file"
    fi
    
    # Insert before </body> tag
    awk -v inject="$inject_script" '
    /<\/body>/ {
        print inject
    }
    { print }
    ' "$temp_file" > "${HTML_FILE}.new"
    
    mv "${HTML_FILE}.new" "$HTML_FILE"
    rm -f "$temp_file"
}

# Main loop
UPDATE_COUNT=0
while true; do
    UPDATE_COUNT=$((UPDATE_COUNT + 1))
    
    echo -e "${BLUE}[$(date '+%H:%M:%S')]${NC} Fetching blockchain data... (Update #${UPDATE_COUNT})"
    
    # Fetch data
    fetch_blockchain_data
    
    # Create JSON data file (for polling)
    create_json_data
    
    # Update HTML with injected data
    update_html
    
    # Display status
    if [ "$IS_CONNECTED" = "true" ]; then
        echo -e "  ${GREEN}✓ Connected${NC} | Chain ID: ${GREEN}${CHAIN_ID_DEC}${NC} | Block: ${GREEN}${BLOCK_NUMBER_DEC}${NC} | Gas: ${GREEN}${GAS_PRICE}${NC}"
    else
        echo -e "  ${RED}✗ Disconnected${NC} | Retrying in ${UPDATE_INTERVAL}s..."
    fi
    
    echo ""
    
    # Wait before next update
    sleep "$UPDATE_INTERVAL"
done

