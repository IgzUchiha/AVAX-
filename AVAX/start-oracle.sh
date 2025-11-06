#!/bin/bash

# Startup script for FUEL L1 Oracle API Dashboard

echo "=========================================="
echo "FUEL L1 Oracle API Dashboard"
echo "=========================================="
echo ""

# Check if Python 3 is available
if ! command -v python3 &> /dev/null; then
    echo "❌ Error: Python 3 is not installed"
    echo "Please install Python 3 to run the Oracle API"
    exit 1
fi

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install/update dependencies
echo "Installing dependencies..."
pip install -q --upgrade pip
pip install -q -r requirements.txt

# Load environment variables if .env.oracle exists
if [ -f .env.oracle ]; then
    echo "Loading configuration from .env.oracle..."
    export $(cat .env.oracle | grep -v '^#' | xargs)
fi

echo ""
echo "=========================================="
echo "Starting Oracle API Server..."
echo "=========================================="
echo ""

# Check if port 5001 is available, if not try 5002, etc.
PORT=5001
if [ -n "$ORACLE_PORT" ]; then
    PORT=$ORACLE_PORT
fi

echo "Attempting to start on port $PORT..."
echo "(If port is in use, the script will find another available port)"
echo ""
echo "Press Ctrl+C to stop"
echo "=========================================="
echo ""

# Start the server (Python will find an available port)
python3 oracle-api.py

