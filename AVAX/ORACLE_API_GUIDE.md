# FUEL L1 Oracle API Dashboard Guide

A real-time Python Flask API that acts as an Oracle for your blockchain, providing live data updates every second.

## Quick Start

### Method 1: Using Startup Script (Recommended)

```bash
./start-oracle.sh
```

This will:
- Create a virtual environment (if needed)
- Install all dependencies
- Start the Oracle API server

### Method 2: Manual Setup

```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Start server
python3 oracle-api.py
```

## Access the Dashboard

Once running, open your browser to:
- **Dashboard**: http://localhost:5000
- **API Status**: http://localhost:5000/api/status

## Features

### Real-time Updates
- ✅ Updates every **1 second** automatically
- ✅ Background thread fetches blockchain data continuously
- ✅ No CORS issues (Python backend handles requests)
- ✅ HTML/JavaScript frontend with live updates

### Dashboard Tabs

1. **📊 Overview** - Real-time blockchain metrics
   - Network Status
   - Chain ID (decimal & hex)
   - Current Block Number
   - Gas Price
   - Node Version
   - Network ID
   - Node ID
   - Block Timestamp
   - Pending Transactions

2. **📦 Blocks** - Recent blocks viewer
   - Last 10 blocks
   - Block details (hash, timestamp, transactions)

3. **🔍 Query** - Query blockchain data
   - Get address balance
   - Get transaction count (nonce)
   - Get block by number

4. **💸 Transactions** - Transaction lookup
   - Get transaction by hash

5. **🔌 API** - API endpoint documentation

## API Endpoints

All endpoints return JSON data:

### Status & Info
- `GET /api/status` - Get all blockchain data
- `GET /api/chain-id` - Get chain ID
- `GET /api/block-number` - Get current block number
- `GET /api/gas-price` - Get current gas price
- `GET /api/node-info` - Get node information

### Blocks
- `GET /api/block/<block_num>` - Get specific block (decimal or hex)
- `GET /api/recent-blocks` - Get last 10 blocks

### Addresses
- `GET /api/balance/<address>` - Get address balance
- `GET /api/transaction-count/<address>` - Get transaction count

### Transactions
- `GET /api/transaction/<tx_hash>` - Get transaction by hash

### RPC Proxy
- `POST /api/rpc` - Proxy any RPC call
  ```json
  {
    "method": "eth_blockNumber",
    "params": []
  }
  ```

## Example API Usage

### Get Status (cURL)
```bash
curl http://localhost:5000/api/status
```

### Get Balance (cURL)
```bash
curl http://localhost:5000/api/balance/0xA8B60e1E068806F38974a96229Bb6312d182a0fE
```

### Get Block (cURL)
```bash
curl http://localhost:5000/api/block/12345
```

### JavaScript Fetch
```javascript
// Get status
fetch('http://localhost:5000/api/status')
  .then(res => res.json())
  .then(data => console.log(data));

// Get balance
fetch('http://localhost:5000/api/balance/0xA8B60e1E068806F38974a96229Bb6312d182a0fE')
  .then(res => res.json())
  .then(data => console.log(data));
```

## Architecture

```
┌─────────────────┐
│  HTML/JavaScript│  ← Frontend (oracle-dashboard.html)
│   Dashboard     │
└────────┬────────┘
         │ HTTP Requests
         ▼
┌─────────────────┐
│  Python Flask   │  ← Oracle API (oracle-api.py)
│   API Server    │
└────────┬────────┘
         │ RPC Calls (every 1 second)
         ▼
┌─────────────────┐
│  Phala Blockchain│  ← Your deployed FUEL L1 node
│     Endpoints    │
└─────────────────┘
```

## How It Works

1. **Python Background Thread**: Continuously fetches blockchain data every second
2. **Cache**: Stores latest data in memory for fast access
3. **API Endpoints**: Serve cached data instantly
4. **HTML Dashboard**: Polls API every second for updates
5. **No CORS Issues**: Python backend handles all blockchain requests

## Configuration

Edit `oracle-api.py` to change:

```python
# Update interval (seconds)
time.sleep(1)  # Change this value

# Server port
app.run(host='0.0.0.0', port=5000)  # Change port here

# Blockchain endpoints
BASE_URL = "https://your-endpoint.com"
BLOCKCHAIN_ID = "your-blockchain-id"
```

## Troubleshooting

### Port Already in Use
```bash
# Kill process on port 5000
lsof -ti:5000 | xargs kill -9

# Or change port in oracle-api.py
```

### Module Not Found
```bash
# Make sure virtual environment is activated
source venv/bin/activate

# Reinstall dependencies
pip install -r requirements.txt
```

### Cannot Connect to Blockchain
- Check that your Phala node endpoints are accessible
- Verify `BASE_URL` and `BLOCKCHAIN_ID` in `oracle-api.py`
- Check network connectivity

### Dashboard Shows "Disconnected"
- Check Python server logs for errors
- Verify blockchain endpoints are correct
- Check browser console (F12) for JavaScript errors

## Production Deployment

For production, use a WSGI server like Gunicorn:

```bash
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 oracle-api:app
```

Or use Docker:

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["python", "oracle-api.py"]
```

## Files

- `oracle-api.py` - Python Flask API server
- `oracle-dashboard.html` - HTML/JavaScript frontend
- `requirements.txt` - Python dependencies
- `start-oracle.sh` - Startup script

## Benefits Over Shell Script Approach

1. ✅ **No file modifications** - API serves data, no need to edit HTML
2. ✅ **Faster updates** - In-memory cache, instant responses
3. ✅ **Better scalability** - Can handle multiple clients
4. ✅ **RESTful API** - Standard API endpoints for integration
5. ✅ **No CORS issues** - Server-side requests bypass browser restrictions
6. ✅ **Better error handling** - Python exception handling
7. ✅ **Extensible** - Easy to add new endpoints and features

