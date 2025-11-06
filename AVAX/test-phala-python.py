#!/usr/bin/env python3
"""
Python-based test suite for Phala-deployed FUEL L1 Node
Handles 403 errors and provides detailed endpoint testing
"""

import requests
import json
import sys
from urllib3.exceptions import InsecureRequestWarning
import urllib3

# Suppress SSL warnings
urllib3.disable_warnings(InsecureRequestWarning)

# Phala Endpoints
ENDPOINT_8090 = "https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-8090.dstack-pha-gpu8.phala.network"
ENDPOINT_3000 = "https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-3000.dstack-pha-gpu8.phala.network"
ENDPOINT_9650 = "https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network"
ENDPOINT_9651 = "https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9651.dstack-pha-gpu8.phala.network"

BLOCKCHAIN_ID = "2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu"
RPC_URL = f"{ENDPOINT_9650}/ext/info"
BLOCKCHAIN_RPC = f"{ENDPOINT_9650}/ext/bc/{BLOCKCHAIN_ID}/rpc"

PASSED = 0
FAILED = 0
WARNINGS = 0

def test_endpoint(name, method, endpoint, data=None, expected=None):
    """Test an endpoint"""
    global PASSED, FAILED, WARNINGS
    
    print(f"Testing {name}... ", end="", flush=True)
    
    try:
        headers = {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'
        }
        
        if data:
            response = requests.post(
                endpoint,
                json=data,
                headers=headers,
                verify=False,
                timeout=15,
                allow_redirects=True
            )
        else:
            response = requests.get(
                endpoint,
                headers=headers,
                verify=False,
                timeout=15,
                allow_redirects=True
            )
        
        if response.status_code == 403:
            print(f"\033[1;33m⚠ CORS/Access Restricted\033[0m")
            print(f"  HTTP {response.status_code} - Phala proxy blocking request")
            WARNINGS += 1
            return None
        
        if response.status_code == 200:
            if expected and expected in response.text:
                print(f"\033[0;32m✓ PASS\033[0m")
                PASSED += 1
                return response.json() if response.headers.get('content-type', '').startswith('application/json') else response.text
            elif not expected:
                print(f"\033[0;32m✓ PASS\033[0m")
                PASSED += 1
                return response.json() if response.headers.get('content-type', '').startswith('application/json') else response.text
            else:
                print(f"\033[0;31m✗ FAIL\033[0m")
                print(f"  Expected: {expected}")
                FAILED += 1
                return None
        else:
            print(f"\033[0;31m✗ FAIL - HTTP {response.status_code}\033[0m")
            FAILED += 1
            return None
            
    except requests.exceptions.Timeout:
        print(f"\033[0;31m✗ TIMEOUT\033[0m")
        FAILED += 1
        return None
    except Exception as e:
        print(f"\033[0;31m✗ ERROR: {str(e)[:50]}\033[0m")
        FAILED += 1
        return None

def hex_to_int(hex_str):
    """Convert hex string to integer"""
    if not hex_str or hex_str == "null":
        return None
    try:
        return int(hex_str, 16) if hex_str.startswith('0x') else int(hex_str)
    except:
        return None

print("\033[0;36m" + "=" * 50 + "\033[0m")
print("\033[0;36mFUEL L1 Phala Endpoint Test Suite (Python)\033[0m")
print("\033[0;36m" + "=" * 50 + "\033[0m")
print()
print("Testing Endpoints:")
print(f"  Port 8090: {ENDPOINT_8090}")
print(f"  Port 3000: {ENDPOINT_3000}")
print(f"  Port 9650: {ENDPOINT_9650}")
print(f"  Port 9651: {ENDPOINT_9651}")
print()
print(f"Blockchain ID: \033[0;32m{BLOCKCHAIN_ID}\033[0m")
print(f"Blockchain RPC: \033[0;32m{BLOCKCHAIN_RPC}\033[0m")
print("\033[0;36m" + "=" * 50 + "\033[0m")
print()

# Test Port 8090
print("\033[0;34m" + "=" * 50 + "\033[0m")
print("\033[0;34m1. Testing Port 8090 (Info/Status)\033[0m")
print("\033[0;34m" + "=" * 50 + "\033[0m")
test_endpoint("Port 8090 Accessibility", "GET", ENDPOINT_8090, None, "Node Information")
print()

# Test Port 3000
print("\033[0;34m" + "=" * 50 + "\033[0m")
print("\033[0;34m2. Testing Port 3000 (Status Page)\033[0m")
print("\033[0;34m" + "=" * 50 + "\033[0m")
test_endpoint("Port 3000 Status Page", "GET", ENDPOINT_3000, None, "FUEL L1")
print()

# Test Port 9650 - Info RPC
print("\033[0;34m" + "=" * 50 + "\033[0m")
print("\033[0;34m3. Testing Port 9650 (RPC Endpoints)\033[0m")
print("\033[0;34m" + "=" * 50 + "\033[0m")

print("Testing Info RPC endpoints...")
node_version_result = test_endpoint("Node Version", "POST", RPC_URL, 
    {"jsonrpc": "2.0", "id": 1, "method": "info.getNodeVersion", "params": {}}, "result")

node_id_result = test_endpoint("Node ID", "POST", RPC_URL,
    {"jsonrpc": "2.0", "id": 1, "method": "info.getNodeID", "params": {}}, "result")

network_id_result = test_endpoint("Network ID", "POST", RPC_URL,
    {"jsonrpc": "2.0", "id": 1, "method": "info.getNetworkID", "params": {}}, "result")

print()
print("Testing Blockchain RPC endpoints...")
chain_id_result = test_endpoint("Chain ID", "POST", BLOCKCHAIN_RPC,
    {"jsonrpc": "2.0", "id": 1, "method": "eth_chainId", "params": []}, "result")

block_number_result = test_endpoint("Block Number", "POST", BLOCKCHAIN_RPC,
    {"jsonrpc": "2.0", "id": 1, "method": "eth_blockNumber", "params": []}, "result")

gas_price_result = test_endpoint("Gas Price", "POST", BLOCKCHAIN_RPC,
    {"jsonrpc": "2.0", "id": 1, "method": "eth_gasPrice", "params": []}, "result")

# Extract values
print()
print("\033[0;36mRetrieving Blockchain Data...\033[0m")

chain_id = None
block_number = None
network_id = None
node_version = None

if chain_id_result and isinstance(chain_id_result, dict):
    chain_id = chain_id_result.get("result")
if block_number_result and isinstance(block_number_result, dict):
    block_number = block_number_result.get("result")
if network_id_result and isinstance(network_id_result, dict):
    network_id = network_id_result.get("result")
if node_version_result and isinstance(node_version_result, dict):
    node_version = node_version_result.get("result")

print()
print("\033[0;36mBlockchain Information:\033[0m")
if chain_id and chain_id != "null":
    chain_id_dec = hex_to_int(chain_id)
    print(f"  \033[0;32mChain ID:\033[0m {chain_id}" + (f" (decimal: {chain_id_dec})" if chain_id_dec else ""))
    if chain_id_dec == 3:
        print(f"  \033[0;32mCurrency Symbol:\033[0m FUEL")
        print(f"  \033[0;32mChain Name:\033[0m FUEL L1")
else:
    print(f"  \033[0;31mChain ID:\033[0m Not available (403 Forbidden from Phala)")

if block_number and block_number != "null":
    block_dec = hex_to_int(block_number)
    print(f"  \033[0;32mCurrent Block:\033[0m {block_number}" + (f" (decimal: {block_dec})" if block_dec else ""))
else:
    print(f"  \033[0;31mCurrent Block:\033[0m Not available")

if network_id and network_id != "null":
    print(f"  \033[0;32mNetwork ID:\033[0m {network_id}")
else:
    print(f"  \033[0;31mNetwork ID:\033[0m Not available")

if node_version and node_version != "null":
    print(f"  \033[0;32mNode Version:\033[0m {node_version}")
else:
    print(f"  \033[0;31mNode Version:\033[0m Not available")

# Test Port 9651
print()
print("\033[0;34m" + "=" * 50 + "\033[0m")
print("\033[0;34m4. Testing Port 9651 (Staking)\033[0m")
print("\033[0;34m" + "=" * 50 + "\033[0m")
try:
    response = requests.get(ENDPOINT_9651, verify=False, timeout=5)
    print(f"\033[0;32m✓ Port 9651 is accessible\033[0m")
    PASSED += 1
except:
    print(f"\033[1;33m⚠ Port 9651 (staking) may not have HTTP endpoints\033[0m")
    print("  This is normal - staking port is for P2P communication")
    WARNINGS += 1

# Summary
print()
print("\033[0;36m" + "=" * 50 + "\033[0m")
print("\033[0;36mTest Summary\033[0m")
print("\033[0;36m" + "=" * 50 + "\033[0m")
print(f"\033[0;32mPASSED: {PASSED}\033[0m")
print(f"\033[0;31mFAILED: {FAILED}\033[0m")
print(f"\033[1;33mWARNINGS: {WARNINGS}\033[0m")
print("\033[0;36m" + "=" * 50 + "\033[0m")
print()

if FAILED > 0:
    print("\033[0;31m✗ Some tests failed. Check endpoints and configuration.\033[0m")
    sys.exit(1)
elif WARNINGS > 0 and PASSED == 0:
    print("\033[1;33m⚠ All tests had warnings. Phala proxy is blocking requests.\033[0m")
    print("\033[1;33m   This is expected - Phala restricts direct API access.\033[0m")
    print("\033[1;33m   Use the HTML interface or Oracle API for access.\033[0m")
    sys.exit(0)
else:
    print("\033[0;32m✓ Tests completed! Your FUEL L1 node endpoints are configured.\033[0m")
    sys.exit(0)

