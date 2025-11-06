#!/bin/bash

# Quick start script for Oracle API with Phala endpoint
# Updates .env.oracle and starts the API

set -e

echo "=========================================="
echo "FUEL L1 Oracle API Dashboard"
echo "=========================================="
echo ""

# Check if .env.oracle exists, create if not
if [ ! -f .env.oracle ]; then
    echo "Creating .env.oracle..."
    cat > .env.oracle <<EOF
BLOCKCHAIN_BASE_URL=https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network
BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE
EOF
fi

# Allow user to update endpoint
echo "Current Phala endpoint:"
grep BLOCKCHAIN_BASE_URL .env.oracle | head -1
echo ""
read -p "Update Phala endpoint? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    read -p "Enter new Phala endpoint (port 9650): " NEW_ENDPOINT
    if [ -n "$NEW_ENDPOINT" ]; then
        sed -i.bak "s|BLOCKCHAIN_BASE_URL=.*|BLOCKCHAIN_BASE_URL=$NEW_ENDPOINT|" .env.oracle
        echo "✓ Updated endpoint"
    fi
fi

# Stop any existing Oracle API
echo ""
echo "Stopping any existing Oracle API..."
pkill -f "python.*oracle-api.py" 2>/dev/null || true
sleep 1

# Start Oracle API
echo "Starting Oracle API..."
./start-oracle.sh

