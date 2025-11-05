# FUEL L1 Avalanche Testnet Node - Docker Deployment

Production-ready Docker deployment for FUEL L1 Avalanche blockchain node with Phala ALA integration.

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose installed
- Docker Hub account (for pushing images)
- Phala tappd socket available at `/var/run/tappd.sock` (optional but recommended)

### Deploy with Docker Compose

1. **Configure environment**
   ```bash
   cp env.example .env
   # Edit .env with your settings
   ```

2. **Build and start**
   ```bash
   docker-compose build
   docker-compose up -d
   ```

3. **View logs**
   ```bash
   docker logs -f fuel-l1-node
   ```

### Deploy Standalone Docker

```bash
docker build -t fuel-l1-node:latest .
docker run -d \
  --name fuel-l1-node \
  -p 9650:9650 \
  -p 9651:9651 \
  -p 3000:3000 \
  -v /var/run/tappd.sock:/var/run/tappd.sock \
  -e NETWORK_MODE=testnet \
  -e BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu \
  -e PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE \
  fuel-l1-node:latest
```

## 📋 Configuration

### Environment Variables

Create `.env` file from `env.example`:

```bash
# Network Mode: testnet (Fuji), local, or mainnet
NETWORK_MODE=testnet

# Blockchain Configuration
BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
CHAIN_NAME=fuel-l1
VALIDATOR_OWNER=0xA8B60e1E068806F38974a96229Bb6312d182a0fE

# Subnet-EVM Version
SUBNET_EVM_VERSION=v0.6.8

# Logging
LOG_LEVEL=info

# Phala Integration
PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE

# Docker Hub (for pushing)
DOCKER_USERNAME=your-dockerhub-username
```

### Network Modes

- **testnet** (default): Connects to Avalanche Fuji Testnet (Network ID: 5)
- **local**: Standalone local network (Network ID: 1337)
- **mainnet**: Connects to Avalanche Mainnet (Network ID: 1)

## 🔧 Node Configuration

### FUEL L1 Details

- **Blockchain ID**: `2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu`
- **RPC Endpoint**: `http://127.0.0.1:9650`
- **Blockchain RPC**: `http://127.0.0.1:9650/ext/bc/2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/rpc`
- **Staking Port**: `9651`
- **Status Page**: `http://127.0.0.1:3000` - Web interface showing node configuration and RPC endpoints
- **Validator Management**: Proof of Stake
- **Validator Owner**: `0xA8B60e1E068806F38974a96229Bb6312d182a0fE`

### Phala Integration

The node automatically connects to Phala's tappd socket when available:
- **Socket Path**: `/var/run/tappd.sock`
- **API Key**: Configured via `PHALA_API_KEY` environment variable
- **Health Checks**: Monitors tappd connectivity

## 🐳 Docker Hub Deployment

### Build and Push (AMD64 for Phala)

**Important**: This image is built for `linux/amd64` architecture to ensure compatibility with Phala tappd.

```bash
# Quick build and push
./build-dockerhub.sh
```

Or manually:

```bash
# Set your Docker Hub username
export DOCKER_USERNAME=your-username

# Build for AMD64 architecture
docker buildx build --platform linux/amd64 -t ${DOCKER_USERNAME}/fuel-l1-node:latest --load .

# Push
docker login
docker push ${DOCKER_USERNAME}/fuel-l1-node:latest
```

### Deploy from Docker Hub

```bash
# Update docker-compose.yml image reference
image: your-username/fuel-l1-node:latest

# Pull and start
docker-compose pull
docker-compose up -d
```

## 🌐 Status Page

A web-based status page is available on port 3000 showing:
- Node configuration (Blockchain ID, Network Mode, Network ID)
- RPC endpoint URLs
- API method examples
- Health status indicators

Access the status page at: `http://127.0.0.1:3000` or `http://localhost:3000`

The status page provides a user-friendly interface to view:
- ✅ Node configuration details
- ✅ All available RPC endpoints
- ✅ Example API calls
- ✅ Copy-to-clipboard functionality for endpoints

## 🔍 Health Checks

Built-in health checks monitor:
- RPC endpoint availability
- Bootstrap status
- Blockchain endpoint connectivity
- Phala tappd socket availability

Health checks run automatically every 30 seconds. Manual check:

```bash
docker exec fuel-l1-node /usr/local/bin/healthcheck.sh
```

## 📊 Monitoring

### View Logs

```bash
# Follow logs
docker logs -f fuel-l1-node

# Last 100 lines
docker logs --tail 100 fuel-l1-node
```

### Check Status

```bash
# Container status
docker ps | grep fuel-l1-node

# Health status
docker inspect fuel-l1-node --format='{{.State.Health.Status}}'
```

### Access Status Page

Open your browser and navigate to:
- **Local**: `http://localhost:3000`
- **Remote**: `http://YOUR_NODE_IP:3000`

The status page displays:
- Node configuration (Blockchain ID, Network Mode, Network ID)
- All RPC endpoints with copy buttons
- Example API calls
- Health status indicators

### Test RPC Endpoint

```bash
# Node version
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNodeVersion","params":{}}' \
  -H 'content-type:application/json;' \
  http://127.0.0.1:9650/ext/info | jq

# Network ID
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.getNetworkID","params":{}}' \
  -H 'content-type:application/json;' \
  http://127.0.0.1:9650/ext/info | jq

# Bootstrap status
curl -X POST \
  --data '{"jsonrpc":"2.0","id":1,"method":"info.isBootstrapped","params":{"chain":"X"}}' \
  -H 'content-type:application/json;' \
  http://127.0.0.1:9650/ext/info | jq

# Test status page
curl http://127.0.0.1:3000
```

## 🔄 Operations

### Restart Node

```bash
docker-compose restart
```

### Stop Node

```bash
docker-compose down
```

### Clean Restart (wipes data)

```bash
docker-compose down -v
docker-compose up -d
```

### Access Container Shell

```bash
docker exec -it fuel-l1-node /bin/bash
```

## 🏗️ Project Structure

```
AVAX/
├── Dockerfile                 # Docker image definition
├── docker-compose.yml         # Docker Compose configuration
├── entrypoint.sh             # Container startup script
├── init-testnet.sh            # Testnet initialization
├── healthcheck.sh             # Health monitoring script
├── status-server.py           # Status page web server
├── env.example                # Environment template
├── .dockerignore              # Docker build exclusions
├── .gitignore                 # Git exclusions
├── config/
│   ├── node.json             # Node configuration
│   └── chains/
│       └── 2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu/
│           └── config.json    # Chain-specific config
└── README.md                 # This file
```

## 🐛 Troubleshooting

### Node Won't Start

```bash
# Check Docker is running
docker info

# View logs
docker logs fuel-l1-node

# Check initialization
docker exec fuel-l1-node ls -la /root/.avalanchego/
```

### Port Already in Use

```bash
# Find what's using port 9650
lsof -i :9650

# Change port in docker-compose.yml
ports:
  - "9651:9650"  # Use different external port
```

### Node Not Syncing (testnet/mainnet)

- Wait longer (initial sync can take 4-8 hours for testnet)
- Check internet connectivity
- Verify firewall allows outbound connections
- Check disk space (requires 50GB+ for testnet)

### Phala tappd Socket Not Found

This is optional. To enable:
1. Ensure Phala node is running
2. Verify socket exists: `ls -la /var/run/tappd.sock`
3. Check permissions

## 🔐 Security

- Never commit `.env` file (already in `.gitignore`)
- Protect your `PHALA_API_KEY`
- Use secure keys for production
- Regularly update AvalancheGo version in Dockerfile

## 📚 Additional Resources

- [Avalanche Documentation](https://docs.avax.network/)
- [Subnet Development](https://docs.avax.network/subnets)
- [Phala Documentation](https://docs.phala.network/)

## 📝 License

MIT

---

**Ready for Production Deployment** ✅
