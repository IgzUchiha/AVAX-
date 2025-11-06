# Real-time HTML Update Guide

This guide explains how to use the real-time HTML updater script to populate your blockchain API page with live data.

## Quick Start

### Method 1: Real-time Updates (Recommended)

1. **Start the real-time updater script** (in one terminal):
   ```bash
   ./update-html-realtime.sh
   ```
   This script will:
   - Fetch blockchain data every 5 seconds
   - Update `blockchain-api.data.json` with latest data
   - Inject data directly into the HTML file

2. **Start the local HTTP server** (in another terminal):
   ```bash
   ./serve-html.sh
   ```

3. **Open the HTML page in your browser**:
   ```
   http://localhost:8080/blockchain-api.html
   ```

The HTML page will automatically load data from `blockchain-api.data.json` every 5 seconds, showing:
- ✅ Connection status (Connected/Disconnected)
- 🔗 Chain ID
- 📦 Current Block Number
- ⛽ Gas Price
- 🖥️ Node Version
- 🌐 Network ID

### Method 2: Standalone HTML (Direct File)

If you just want to open the HTML file directly:

1. Run the updater script once:
   ```bash
   ./update-html-realtime.sh
   ```
   (Press Ctrl+C after it updates once)

2. Open `blockchain-api.html` in your browser (double-click or `open blockchain-api.html`)

   Note: The injected data will be visible, but auto-updates require the server method above.

## Configuration

### Environment Variables

You can customize the script behavior:

```bash
# Change update interval (default: 5 seconds)
UPDATE_INTERVAL=10 ./update-html-realtime.sh

# Use different HTML file
HTML_FILE=my-api.html ./update-html-realtime.sh

# Use different blockchain endpoint
BASE_URL=https://your-node.com ./update-html-realtime.sh
```

### Change Server Port

```bash
PORT=3000 ./serve-html.sh
```

## How It Works

1. **Shell Script (`update-html-realtime.sh`)**:
   - Uses `curl` to bypass CORS restrictions
   - Fetches data from Phala blockchain endpoints
   - Creates `blockchain-api.data.json` with latest data
   - Injects JavaScript variables into HTML

2. **HTML File (`blockchain-api.html`)**:
   - Tries to load `blockchain-api.data.json` on load
   - Falls back to direct RPC calls if JSON unavailable
   - Auto-refreshes every 5 seconds

3. **HTTP Server (`serve-html.sh`)**:
   - Serves files via HTTP (required for JSON fetch)
   - Prevents CORS issues when loading JSON

## Troubleshooting

### "Disconnected" Status

- Check if `update-html-realtime.sh` is running
- Verify blockchain endpoints are accessible:
  ```bash
  curl -k https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/info
  ```

### No Data Showing

- Ensure the script is updating the JSON file:
  ```bash
  cat blockchain-api.data.json
  ```

- Check browser console for errors (F12 → Console)

- Make sure you're accessing via HTTP server, not `file://`

### Script Errors

- Install `jq` for better JSON parsing:
  ```bash
  # macOS
  brew install jq
  
  # Ubuntu/Debian
  sudo apt-get install jq
  ```

## Example Output

When running `update-html-realtime.sh`, you'll see:

```
========================================
FUEL L1 Real-time HTML Updater
========================================
HTML File: blockchain-api.html
Update Interval: 5s
Blockchain RPC: https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
========================================

[10:30:45] Fetching blockchain data... (Update #1)
  JSON data saved to: blockchain-api.data.json
  ✓ Connected | Chain ID: 1337 | Block: 12345 | Gas: 0x5f5e100

[10:30:50] Fetching blockchain data... (Update #2)
  JSON data saved to: blockchain-api.data.json
  ✓ Connected | Chain ID: 1337 | Block: 12346 | Gas: 0x5f5e100
```

## Stopping

- Press `Ctrl+C` in the terminal running `update-html-realtime.sh`
- Press `Ctrl+C` in the terminal running `serve-html.sh`

