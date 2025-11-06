#!/bin/bash

# Simple HTTP server to serve the HTML file and JSON data
# This allows the HTML to fetch the JSON file without CORS issues

PORT="${PORT:-8080}"
HTML_FILE="${HTML_FILE:-blockchain-api.html}"

echo "=========================================="
echo "Starting HTTP Server for FUEL L1 API"
echo "=========================================="
echo "HTML File: $HTML_FILE"
echo "Port: $PORT"
echo ""
echo "Open in browser: http://localhost:$PORT/$HTML_FILE"
echo ""
echo "Press Ctrl+C to stop"
echo "=========================================="
echo ""

# Check if Python 3 is available
if command -v python3 >/dev/null 2>&1; then
    python3 -m http.server "$PORT"
elif command -v python >/dev/null 2>&1; then
    python -m SimpleHTTPServer "$PORT"
else
    echo "Error: Python not found. Please install Python to run the server."
    exit 1
fi

