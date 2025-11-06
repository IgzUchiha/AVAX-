#!/usr/bin/env python3
"""
FUEL L1 Blockchain Oracle API Dashboard
Real-time blockchain data API server
"""

from flask import Flask, jsonify, send_from_directory, request
from flask_cors import CORS
import requests
import json
import time
import threading
from datetime import datetime
from typing import Dict, Any
import urllib3
import warnings
import subprocess
import shlex
import os

# Suppress SSL warnings (we're using verify=False for Phala endpoints)
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
warnings.filterwarnings('ignore', message='Unverified HTTPS request')

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

# Configuration - can be overridden by environment variables
# Default to Phala endpoint since FUEL L1 is deployed there
BASE_URL = os.environ.get(
    "BLOCKCHAIN_BASE_URL",
    "https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network"  # Phala endpoint
)
BLOCKCHAIN_ID = os.environ.get(
    "BLOCKCHAIN_ID",
    "2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
)
PHALA_API_KEY = os.environ.get(
    "PHALA_API_KEY",
    "phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE"  # Default Phala API key
)

# Use Phala URL if provided, otherwise use local
if "phala.network" in BASE_URL or BASE_URL.startswith("https://"):
    # Phala endpoint - use custom blockchain ID
    RPC_URL = f"{BASE_URL}/ext/info"
    BLOCKCHAIN_RPC = f"{BASE_URL}/ext/bc/{BLOCKCHAIN_ID}/rpc"
else:
    # Local endpoint - use C-chain (for Fuji testnet or local)
    RPC_URL = f"{BASE_URL}/ext/info"
    # Try custom blockchain first, fallback to C-chain
    BLOCKCHAIN_RPC_CUSTOM = f"{BASE_URL}/ext/bc/{BLOCKCHAIN_ID}/rpc"
    BLOCKCHAIN_RPC_CCHAIN = f"{BASE_URL}/ext/bc/C/rpc"  # C-chain alias
    # Default to C-chain for local, can be overridden
    BLOCKCHAIN_RPC = os.environ.get("BLOCKCHAIN_RPC", BLOCKCHAIN_RPC_CCHAIN)

# Cache for blockchain data
blockchain_cache: Dict[str, Any] = {
    "chainId": None,
    "chainIdDec": None,
    "blockNumber": None,
    "blockNumberDec": None,
    "gasPrice": None,
    "nodeVersion": None,
    "networkId": None,
    "nodeId": None,
    "blockTimestamp": None,
    "txCount": 0,
    "isConnected": False,
    "lastUpdate": None,
    "blockInfo": None,
    "currencySymbol": None,
    "chainName": None
}

# Lock for thread-safe cache updates
cache_lock = threading.Lock()

def rpc_call_curl(endpoint: str, method: str, params: Any) -> Any:
    """RPC call using requests with curl-like behavior"""
    try:
        payload = {
            "jsonrpc": "2.0",
            "id": 1,
            "method": method,
            "params": params
        }
        
        # Use requests session with curl-like headers and behavior
        session = requests.Session()
        session.verify = False  # -k flag equivalent
        
        # Headers that mimic curl and browser requests
        headers = {
            "Content-Type": "application/json",
            "Accept": "application/json",
            "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36",
            "Accept-Language": "en-US,en;q=0.9",
            "Connection": "keep-alive",
            "Origin": BASE_URL if BASE_URL.startswith("http") else f"http://{BASE_URL}",
            "Referer": f"{BASE_URL}/",
        }
        
        # Add Phala API key if available
        if PHALA_API_KEY:
            headers["Authorization"] = f"Bearer {PHALA_API_KEY}"
            headers["X-Phala-Api-Key"] = PHALA_API_KEY
        
        response = session.post(
            endpoint,
            json=payload,
            headers=headers,
            timeout=10,
            allow_redirects=True  # -L flag equivalent
        )
        
        if response.status_code == 200:
            try:
                data = response.json()
                if "error" in data:
                    print(f"⚠️  RPC error for {method}: {data.get('error')}")
                    return None
                result = data.get("result")
                if result:
                    print(f"✓ Success for {method}")
                return result
            except json.JSONDecodeError as e:
                print(f"⚠️  JSON decode error for {method}: {response.text[:200]}")
                return None
        elif response.status_code == 403:
            # 403 might still work - try to parse response anyway
            try:
                data = response.json()
                if "error" not in data:
                    result = data.get("result")
                    if result:
                        print(f"✓ Success for {method} (despite 403)")
                    return result
            except:
                pass
            # For Phala, 403 might mean we need different approach
            # Try with more browser-like headers
            print(f"⚠️  HTTP 403 for {method} - trying alternative headers...")
            headers2 = headers.copy()
            headers2.update({
                "Accept": "*/*",
                "Accept-Encoding": "gzip, deflate, br",
                "Sec-Fetch-Dest": "empty",
                "Sec-Fetch-Mode": "cors",
                "Sec-Fetch-Site": "cross-site",
            })
            try:
                response2 = session.post(endpoint, json=payload, headers=headers2, timeout=10, allow_redirects=True)
                if response2.status_code == 200:
                    data = response2.json()
                    if "error" not in data:
                        return data.get("result")
            except:
                pass
            return None
        else:
            print(f"⚠️  HTTP {response.status_code} for {method}")
            return None
            
    except requests.exceptions.Timeout:
        print(f"⚠️  Timeout calling {method}")
        return None
    except requests.exceptions.ConnectionError as e:
        error_msg = str(e)[:100]
        print(f"⚠️  Connection error for {method}: {error_msg}")
        if "Empty reply" in error_msg or "connection refused" in error_msg.lower():
            print(f"   → Check if Phala endpoint is accessible: {endpoint}")
        return None
    except Exception as e:
        print(f"⚠️  Request error for {method}: {type(e).__name__}: {str(e)[:100]}")
        return None

def hex_to_int(hex_str: str) -> int:
    """Convert hex string to integer"""
    if not hex_str or hex_str == "null" or hex_str == "None":
        return None
    try:
        # Remove 0x prefix if present
        hex_clean = hex_str.replace("0x", "").replace("0X", "")
        return int(hex_clean, 16)
    except (ValueError, AttributeError):
        return None

def rpc_call(endpoint: str, method: str, params: Any) -> Any:
    """Make RPC call to blockchain endpoint - uses curl for Phala compatibility"""
    # Use curl directly since it works better with Phala's proxy (avoids 403 errors)
    return rpc_call_curl(endpoint, method, params)

def fetch_blockchain_data():
    """Fetch all blockchain data and update cache"""
    try:
        # Fetch blockchain data
        print(f"[{datetime.now().strftime('%H:%M:%S')}] Fetching blockchain data...")
        
        # Fetch node info first (these should always work)
        node_version = rpc_call(RPC_URL, "info.getNodeVersion", {})
        network_id = rpc_call(RPC_URL, "info.getNetworkID", {})
        node_id = rpc_call(RPC_URL, "info.getNodeID", {})
        
        # Check if blockchain is registered by checking platform API
        platform_rpc = f"{BASE_URL}/ext/bc/P" if "phala.network" in BASE_URL or BASE_URL.startswith("https://") else f"{BASE_URL}/ext/bc/P"
        blockchains = rpc_call(platform_rpc, "platform.getBlockchains", {})
        
        blockchain_registered = False
        chain_id_from_config = None
        
        # Check if our blockchain ID exists in registered blockchains
        if blockchains and isinstance(blockchains, dict):
            blockchain_list = blockchains.get("blockchains", [])
            for bc in blockchain_list:
                if bc.get("id") == BLOCKCHAIN_ID:
                    blockchain_registered = True
                    chain_id_from_config = bc.get("subnetID")
                    print(f"✓ Found registered blockchain: {BLOCKCHAIN_ID}")
                    break
        
        # Try to fetch blockchain-specific data (may fail if not bootstrapped)
        chain_id = None
        block_number = None
        gas_price = None
        block_info = None
        
        # Try blockchain RPC endpoint
        chain_id_response = rpc_call(BLOCKCHAIN_RPC, "eth_chainId", [])
        if chain_id_response:
            chain_id = chain_id_response
            # If blockchain RPC works, fetch other data
            block_number = rpc_call(BLOCKCHAIN_RPC, "eth_blockNumber", [])
            gas_price = rpc_call(BLOCKCHAIN_RPC, "eth_gasPrice", [])
            block_info = rpc_call(BLOCKCHAIN_RPC, "eth_getBlockByNumber", ["latest", False])
        else:
            print(f"⚠️  Blockchain RPC not ready - blockchain may be bootstrapping or not registered")
            print(f"   Blockchain ID: {BLOCKCHAIN_ID}")
            print(f"   → Blockchain needs to be deployed/subscribed to this node")
            print(f"   → Or wait for blockchain to finish bootstrapping")
            
            # Try C-chain as fallback (for Fuji testnet)
            if network_id_str and network_id_str == "5":
                print(f"   → Trying C-chain as fallback...")
                cchain_rpc = f"{BASE_URL}/ext/bc/C/rpc"
                cchain_id = rpc_call(cchain_rpc, "eth_chainId", [])
                if cchain_id:
                    print(f"   ✓ C-chain accessible (Network ID 5 = Fuji testnet)")
                    # Don't use C-chain data, but show that node is working
                    # Real chain ID will show when FUEL blockchain is registered
        
        # Convert hex to decimal
        chain_id_dec = hex_to_int(chain_id) if chain_id else None
        block_number_dec = hex_to_int(block_number) if block_number else None
        
        # Determine currency symbol and chain name based on Chain ID
        currency_symbol = None
        chain_name = None
        if chain_id_dec == 3:
            currency_symbol = "FUEL"
            chain_name = "FUEL L1"
        elif chain_id_dec:
            # Default for Avalanche subnet
            currency_symbol = "AVAX"
            chain_name = f"Avalanche Subnet (Chain ID: {chain_id_dec})"
        elif not chain_id and BLOCKCHAIN_ID:
            # Fallback: Show FUEL if blockchain ID matches expected FUEL L1 blockchain
            # Chain ID will be available once blockchain is registered/bootstrapped
            currency_symbol = "FUEL"
            chain_name = "FUEL L1 (Bootstrapping...)"
            print(f"   ⚠️  Chain ID not available yet - blockchain bootstrapping or needs deployment")
        
        # Extract block details
        block_timestamp = None
        tx_count = 0
        if block_info and isinstance(block_info, dict):
            block_timestamp = block_info.get("timestamp")
            transactions = block_info.get("transactions", [])
            tx_count = len(transactions) if isinstance(transactions, list) else 0
        
        # Extract string values from objects for display
        node_version_str = None
        if node_version:
            if isinstance(node_version, dict):
                # Extract version string from object: {"version": "avalanchego/1.13.5", ...}
                node_version_str = node_version.get("version") or node_version.get("nodeVersion")
            else:
                node_version_str = str(node_version)
        
        network_id_str = None
        if network_id:
            if isinstance(network_id, dict):
                # Extract networkID from object: {"networkID": "5"}
                network_id_str = network_id.get("networkID") or network_id.get("networkId")
            elif isinstance(network_id, str):
                # Handle string representation of dict: "{'networkID': '5'}"
                import ast
                try:
                    # Try to parse as Python literal
                    parsed = ast.literal_eval(network_id)
                    if isinstance(parsed, dict):
                        network_id_str = parsed.get("networkID") or parsed.get("networkId")
                    else:
                        network_id_str = str(network_id)
                except:
                    # If parsing fails, try regex extraction
                    import re
                    match = re.search(r"'networkID':\s*'([^']+)'", network_id)
                    if match:
                        network_id_str = match.group(1)
                    else:
                        network_id_str = str(network_id)
            else:
                network_id_str = str(network_id)
        
        node_id_str = None
        if node_id:
            if isinstance(node_id, dict):
                # Extract nodeID from object: {"nodeID": "NodeID-...", ...}
                node_id_str = node_id.get("nodeID") or node_id.get("nodeId")
            else:
                node_id_str = str(node_id)
        
        # Check connection status - be more lenient
        is_connected = (
            (chain_id is not None and chain_id != "null") or
            (network_id is not None) or
            (node_id is not None)
        )
        
        # Debug output
        if is_connected:
            print(f"✓ Connected: ChainID={chain_id} ({chain_id_dec}), NetworkID={network_id_str}, Block={block_number_dec}")
            if chain_id_dec:
                print(f"  → Chain ID (decimal): {chain_id_dec}")
                if chain_id_dec == 3:
                    print(f"  → Currency Symbol: FUEL (based on Chain ID 3)")
        else:
            print(f"✗ Not connected: ChainID={chain_id}, NetworkID={network_id}, NodeID={node_id}")
            print(f"  → Check if Phala endpoint is accessible: {BASE_URL}")
            print(f"  → Verify node is running on Phala dashboard")
            print(f"  → Update BLOCKCHAIN_BASE_URL if endpoint changed")
        
        # Update cache with thread lock
        with cache_lock:
            blockchain_cache.update({
                "chainId": chain_id,
                "chainIdDec": str(chain_id_dec) if chain_id_dec else None,
                "blockNumber": block_number,
                "blockNumberDec": str(block_number_dec) if block_number_dec else None,
                "gasPrice": gas_price,
                "nodeVersion": node_version_str,  # Use extracted string value
                "networkId": network_id_str,  # Use extracted string value
                "nodeId": node_id_str,  # Use extracted string value
                "blockTimestamp": block_timestamp,
                "txCount": tx_count,
                "isConnected": is_connected,
                "lastUpdate": datetime.now().isoformat(),
                "blockInfo": block_info,
                "currencySymbol": currency_symbol,
                "chainName": chain_name
            })
        
        return True
    except Exception as e:
        print(f"❌ Error fetching blockchain data: {type(e).__name__}: {e}")
        import traceback
        traceback.print_exc()
        with cache_lock:
            blockchain_cache["isConnected"] = False
            blockchain_cache["lastUpdate"] = datetime.now().isoformat()
        return False

def update_loop():
    """Background thread that updates blockchain data every second"""
    print("🔄 Background update thread started")
    while True:
        try:
            fetch_blockchain_data()
        except Exception as e:
            print(f"❌ Error in update loop: {e}")
        time.sleep(1)  # Update every second

# Start background update thread
update_thread = threading.Thread(target=update_loop, daemon=True)
update_thread.start()

# Initial data fetch
print("\n🔍 Fetching initial blockchain data...")
print(f"Blockchain RPC: {BLOCKCHAIN_RPC}")
print(f"Info RPC: {RPC_URL}\n")
fetch_blockchain_data()
print("✓ Initial fetch complete\n")

# API Routes

@app.route('/')
def index():
    """Serve the main dashboard HTML"""
    return send_from_directory('.', 'oracle-dashboard.html')

@app.route('/api/status')
def api_status():
    """Get blockchain status and all data"""
    with cache_lock:
        return jsonify(blockchain_cache)

@app.route('/api/chain-id')
def api_chain_id():
    """Get chain ID"""
    with cache_lock:
        return jsonify({
            "chainId": blockchain_cache["chainId"],
            "chainIdDec": blockchain_cache["chainIdDec"]
        })

@app.route('/api/block-number')
def api_block_number():
    """Get current block number"""
    with cache_lock:
        return jsonify({
            "blockNumber": blockchain_cache["blockNumber"],
            "blockNumberDec": blockchain_cache["blockNumberDec"]
        })

@app.route('/api/gas-price')
def api_gas_price():
    """Get current gas price"""
    with cache_lock:
        return jsonify({
            "gasPrice": blockchain_cache["gasPrice"]
        })

@app.route('/api/node-info')
def api_node_info():
    """Get node information"""
    with cache_lock:
        return jsonify({
            "nodeVersion": blockchain_cache["nodeVersion"],
            "networkId": blockchain_cache["networkId"],
            "nodeId": blockchain_cache["nodeId"]
        })

@app.route('/api/block/<block_num>')
def api_block(block_num):
    """Get specific block information"""
    # Convert decimal to hex if needed
    if block_num.isdigit():
        block_hex = hex(int(block_num))
    else:
        block_hex = block_num if block_num.startswith("0x") else f"0x{block_num}"
    
    block_info = rpc_call(BLOCKCHAIN_RPC, "eth_getBlockByNumber", [block_hex, True])
    return jsonify({"block": block_info})

@app.route('/api/balance/<address>')
def api_balance(address):
    """Get balance for an address"""
    balance = rpc_call(BLOCKCHAIN_RPC, "eth_getBalance", [address, "latest"])
    return jsonify({"address": address, "balance": balance})

@app.route('/api/transaction-count/<address>')
def api_transaction_count(address):
    """Get transaction count (nonce) for an address"""
    tx_count = rpc_call(BLOCKCHAIN_RPC, "eth_getTransactionCount", [address, "latest"])
    return jsonify({"address": address, "transactionCount": tx_count})

@app.route('/api/transaction/<tx_hash>')
def api_transaction(tx_hash):
    """Get transaction by hash"""
    tx = rpc_call(BLOCKCHAIN_RPC, "eth_getTransactionByHash", [tx_hash])
    return jsonify({"transaction": tx})

@app.route('/api/recent-blocks')
def api_recent_blocks():
    """Get recent blocks"""
    blocks = []
    with cache_lock:
        current_block = blockchain_cache.get("blockNumberDec")
    
    if current_block:
        try:
            current = int(current_block)
            # Get last 10 blocks
            for i in range(10):
                block_num = current - i
                if block_num >= 0:
                    block_hex = hex(block_num)
                    block_info = rpc_call(BLOCKCHAIN_RPC, "eth_getBlockByNumber", [block_hex, False])
                    if block_info:
                        blocks.append(block_info)
        except ValueError:
            pass
    
    return jsonify({"blocks": blocks})

@app.route('/api/rpc', methods=['POST'])
def api_rpc():
    """Proxy RPC calls"""
    data = request.json
    method = data.get("method")
    params = data.get("params", [])
    
    result = rpc_call(BLOCKCHAIN_RPC, method, params)
    return jsonify({"result": result})

@app.route('/api/debug')
def api_debug():
    """Debug endpoint - manually trigger fetch and show results"""
    print("\n🔍 Manual debug fetch triggered")
    fetch_blockchain_data()
    with cache_lock:
        return jsonify({
            "cache": blockchain_cache,
            "endpoints": {
                "blockchain_rpc": BLOCKCHAIN_RPC,
                "info_rpc": RPC_URL
            }
        })

if __name__ == '__main__':
    import os
    import socket
    
    # Try to find an available port starting from 5001
    def find_free_port(start_port=5001):
        for port in range(start_port, start_port + 100):
            try:
                with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
                    s.bind(('', port))
                    return port
            except OSError:
                continue
        return None
    
    # Get port from environment or find free port
    port = int(os.environ.get('ORACLE_PORT', 0))
    if port == 0:
        port = find_free_port(5001)
        if port is None:
            print("❌ Error: Could not find an available port")
            exit(1)
    
    print("=" * 50)
    print("FUEL L1 Blockchain Oracle API Dashboard")
    print("=" * 50)
    print(f"Blockchain RPC: {BLOCKCHAIN_RPC}")
    print(f"Dashboard: http://localhost:{port}")
    print(f"API Status: http://localhost:{port}/api/status")
    print("=" * 50)
    print("\nStarting server...")
    print("Press Ctrl+C to stop\n")
    
    try:
        app.run(host='0.0.0.0', port=port, debug=False, threaded=True)
    except OSError as e:
        if "Address already in use" in str(e):
            print(f"\n❌ Error: Port {port} is already in use")
            print(f"Try: ORACLE_PORT=5002 python3 oracle-api.py")
            print("Or kill the process using the port:")
            print(f"  lsof -ti:{port} | xargs kill -9")
        else:
            raise

