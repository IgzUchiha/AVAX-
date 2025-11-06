# FUEL L1 Blockchain Testing Guide

## 🧪 Testing Your Phala-Deployed Node

Your FUEL L1 node is deployed at:
- **RPC**: `https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network`
- **Status**: `https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-3000.dstack-pha-gpu8.phala.network`
- **Blockchain RPC**: `https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc`

## 📋 Testing Tools

### 1. Comprehensive Test Suite

```bash
./test-blockchain.sh
```

Tests:
- ✅ Node version, ID, network ID
- ✅ Bootstrap status
- ✅ Blockchain RPC endpoints
- ✅ Block information
- ✅ Account balances
- ✅ Transaction functionality
- ✅ Status page

### 2. Transaction Generator

```bash
./make-transactions.sh
```

Demonstrates:
- Chain information retrieval
- Account balance checking
- Block information
- Transaction preparation

### 3. Interactive HTML API

Open `blockchain-api.html` in your browser for a full CRUD interface.

## 🌐 Using the HTML API

### Features:

1. **Overview Tab**
   - Real-time blockchain stats
   - Chain ID, block number, gas price
   - Node version and network info

2. **Read Data Tab**
   - Get account balances
   - Get transaction counts
   - View block information
   - List recent blocks

3. **Create/Send Tab**
   - Prepare transactions
   - Estimate gas
   - Generate test accounts
   - Create transaction data

4. **Transactions Tab**
   - View transaction details
   - Get transaction receipts
   - Browse recent transactions

5. **Monitor Tab**
   - Real-time block monitoring
   - Pending transaction tracking
   - Network statistics

## 🔧 Manual Testing with cURL

### Test Node Version
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/info
```

### Get Block Number
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

### Get Account Balance
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_getBalance","params":["0xA8B60e1E068806F38974a96229Bb6312d182a0fE","latest"]}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

### Get Latest Block
```bash
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_getBlockByNumber","params":["latest",true]}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

## 📊 Expected Results

When your node is fully operational, you should see:
- ✅ Node version returned
- ✅ Block numbers incrementing
- ✅ Chain ID matching your configuration
- ✅ Accounts with balances
- ✅ Transactions being processed

## 🚀 Next Steps

1. Run the test suite: `./test-blockchain.sh`
2. Open `blockchain-api.html` in your browser
3. Use the interactive interface to explore the blockchain
4. Prepare transactions for signing and sending

---

**Your blockchain is ready for testing!** 🎉

