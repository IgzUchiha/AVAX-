# Quick Start: Testing Your FUEL L1 Node

## 🚀 Your Node Endpoints

- **Status Page**: https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-3000.dstack-pha-gpu8.phala.network
- **RPC Endpoint**: https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network
- **Blockchain RPC**: https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc

## ⚡ Quick Test

### 1. Open Status Page
Visit: https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-3000.dstack-pha-gpu8.phala.network

### 2. Run Test Suite
```bash
./test-blockchain.sh
```

### 3. Open Interactive API
Open `blockchain-api.html` in your browser for full CRUD operations.

## 📋 Test Checklist

- [ ] Status page loads
- [ ] Node version retrievable
- [ ] Block number increasing
- [ ] Account balances readable
- [ ] Transactions can be prepared
- [ ] Blocks can be queried

## 🔧 Manual cURL Tests

```bash
# Test 1: Node Version
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/info

# Test 2: Block Number
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc

# Test 3: Chain ID
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_chainId","params":[]}' \
  -H 'content-type:application/json;' \
  https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc
```

---

**Ready to test!** 🎉

