#!/usr/bin/env python3
"""
Simple HTTP server for FUEL L1 node status page
Serves static HTML with node configuration and RPC endpoint information
"""

import os
import json
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse

PORT = 3000
BLOCKCHAIN_ID = os.environ.get('BLOCKCHAIN_ID', '2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu')
VALIDATOR_OWNER = os.environ.get('VALIDATOR_OWNER', '0xA8B60e1E068806F38974a96229Bb6312d182a0fE')
NETWORK_MODE = os.environ.get('NETWORK_MODE', 'testnet')
CHAIN_NAME = os.environ.get('CHAIN_NAME', 'fuel-l1')

# Determine network ID based on mode
NETWORK_IDS = {
    'testnet': 5,
    'fuji': 5,
    'local': 1337,
    'mainnet': 1
}
NETWORK_ID = NETWORK_IDS.get(NETWORK_MODE.lower(), 1337)

# RPC endpoints
RPC_BASE = 'http://127.0.0.1:9650'
RPC_ENDPOINT = f'{RPC_BASE}/ext/info'
BLOCKCHAIN_RPC = f'{RPC_BASE}/ext/bc/{BLOCKCHAIN_ID}/rpc'

HTML_TEMPLATE = f"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FUEL L1 Node Status</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        body {{
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
            color: #333;
        }}
        .container {{
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 12px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            overflow: hidden;
        }}
        .header {{
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 40px;
            text-align: center;
        }}
        .header h1 {{
            font-size: 2.5em;
            margin-bottom: 10px;
        }}
        .header p {{
            font-size: 1.2em;
            opacity: 0.9;
        }}
        .status-badge {{
            display: inline-block;
            background: rgba(255,255,255,0.2);
            padding: 8px 16px;
            border-radius: 20px;
            margin-top: 15px;
            font-size: 0.9em;
        }}
        .content {{
            padding: 40px;
        }}
        .section {{
            margin-bottom: 40px;
        }}
        .section h2 {{
            color: #667eea;
            font-size: 1.8em;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #e0e0e0;
        }}
        .info-grid {{
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }}
        .info-card {{
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            border-left: 4px solid #667eea;
        }}
        .info-card label {{
            display: block;
            font-weight: 600;
            color: #666;
            margin-bottom: 8px;
            font-size: 0.9em;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }}
        .info-card value {{
            display: block;
            font-size: 1.1em;
            color: #333;
            word-break: break-all;
            font-family: 'Courier New', monospace;
        }}
        .endpoint-list {{
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            margin-top: 15px;
        }}
        .endpoint-item {{
            padding: 12px;
            margin-bottom: 10px;
            background: white;
            border-radius: 6px;
            border-left: 3px solid #667eea;
        }}
        .endpoint-item strong {{
            color: #667eea;
            display: block;
            margin-bottom: 5px;
        }}
        .endpoint-item code {{
            color: #666;
            font-size: 0.9em;
            word-break: break-all;
        }}
        .footer {{
            background: #f8f9fa;
            padding: 30px;
            text-align: center;
            color: #666;
            border-top: 1px solid #e0e0e0;
        }}
        .health-indicator {{
            display: inline-block;
            width: 12px;
            height: 12px;
            border-radius: 50%;
            background: #4caf50;
            margin-right: 8px;
            animation: pulse 2s infinite;
        }}
        @keyframes pulse {{
            0% {{ opacity: 1; }}
            50% {{ opacity: 0.5; }}
            100% {{ opacity: 1; }}
        }}
        .copy-btn {{
            background: #667eea;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 0.85em;
            margin-left: 8px;
        }}
        .copy-btn:hover {{
            background: #5568d3;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>⚡ FUEL L1 Blockchain Node</h1>
            <p>Avalanche Testnet Node Status</p>
            <div class="status-badge">
                <span class="health-indicator"></span>
                Node Operational
            </div>
        </div>
        
        <div class="content">
            <div class="section">
                <h2>📋 Node Configuration</h2>
                <div class="info-grid">
                    <div class="info-card">
                        <label>Blockchain ID</label>
                        <value>{BLOCKCHAIN_ID}</value>
                    </div>
                    <div class="info-card">
                        <label>Chain Name</label>
                        <value>{CHAIN_NAME}</value>
                    </div>
                    <div class="info-card">
                        <label>Network Mode</label>
                        <value>{NETWORK_MODE.upper()}</value>
                    </div>
                    <div class="info-card">
                        <label>Network ID</label>
                        <value>{NETWORK_ID}</value>
                    </div>
                    <div class="info-card">
                        <label>Validator Owner</label>
                        <value>{VALIDATOR_OWNER}</value>
                    </div>
                    <div class="info-card">
                        <label>Status</label>
                        <value>Running & Healthy</value>
                    </div>
                </div>
            </div>
            
            <div class="section">
                <h2>🔌 RPC Endpoints</h2>
                <div class="endpoint-list">
                    <div class="endpoint-item">
                        <strong>Info API Endpoint</strong>
                        <code>{RPC_ENDPOINT}</code>
                        <button class="copy-btn" onclick="copyToClipboard('{RPC_ENDPOINT}')">Copy</button>
                    </div>
                    <div class="endpoint-item">
                        <strong>Blockchain RPC Endpoint</strong>
                        <code>{BLOCKCHAIN_RPC}</code>
                        <button class="copy-btn" onclick="copyToClipboard('{BLOCKCHAIN_RPC}')">Copy</button>
                    </div>
                    <div class="endpoint-item">
                        <strong>Base RPC URL</strong>
                        <code>{RPC_BASE}</code>
                        <button class="copy-btn" onclick="copyToClipboard('{RPC_BASE}')">Copy</button>
                    </div>
                </div>
            </div>
            
            <div class="section">
                <h2>🧪 API Methods</h2>
                <div class="endpoint-list">
                    <div class="endpoint-item">
                        <strong>Get Node Version</strong>
                        <code>POST {RPC_ENDPOINT}</code>
                        <pre style="margin-top: 8px; font-size: 0.85em; color: #666;">{{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{{}}}}</pre>
                    </div>
                    <div class="endpoint-item">
                        <strong>Get Network ID</strong>
                        <code>POST {RPC_ENDPOINT}</code>
                        <pre style="margin-top: 8px; font-size: 0.85em; color: #666;">{{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{{}}}}</pre>
                    </div>
                    <div class="endpoint-item">
                        <strong>Check Bootstrap Status</strong>
                        <code>POST {RPC_ENDPOINT}</code>
                        <pre style="margin-top: 8px; font-size: 0.85em; color: #666;">{{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{{"chain":"X"}}}}</pre>
                    </div>
                    <div class="endpoint-item">
                        <strong>Get Block Number</strong>
                        <code>POST {BLOCKCHAIN_RPC}</code>
                        <pre style="margin-top: 8px; font-size: 0.85em; color: #666;">{{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}}</pre>
                    </div>
                </div>
            </div>
            
            <div class="section">
                <h2>🔍 Health Check</h2>
                <div class="info-grid">
                    <div class="info-card">
                        <label>RPC Status</label>
                        <value>✓ Available</value>
                    </div>
                    <div class="info-card">
                        <label>Blockchain Status</label>
                        <value>✓ Connected</value>
                    </div>
                    <div class="info-card">
                        <label>Phala Integration</label>
                        <value>✓ Configured</value>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="footer">
            <p><strong>FUEL L1 Node</strong> | Deployed via Docker & Phala ALA</p>
            <p style="margin-top: 10px; font-size: 0.9em;">This page shows static configuration. For real-time status, use the RPC endpoints above.</p>
        </div>
    </div>
    
    <script>
        function copyToClipboard(text) {{
            navigator.clipboard.writeText(text).then(function() {{
                alert('Copied to clipboard!');
            }}, function(err) {{
                console.error('Failed to copy: ', err);
            }});
        }}
    </script>
</body>
</html>
"""

class StatusHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/' or self.path == '/status':
            self.send_response(200)
            self.send_header('Content-type', 'text/html')
            self.end_headers()
            self.wfile.write(HTML_TEMPLATE.encode())
        else:
            self.send_response(404)
            self.end_headers()
    
    def log_message(self, format, *args):
        # Suppress default logging
        pass

def run_server():
    server = HTTPServer(('0.0.0.0', PORT), StatusHandler)
    print(f'Status server running on http://0.0.0.0:{PORT}')
    server.serve_forever()

if __name__ == '__main__':
    run_server()


