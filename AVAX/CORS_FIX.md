# CORS/Access Issue Fix

## Issue: 403 Forbidden / CORS Restrictions

Your Phala node may have CORS restrictions preventing direct browser/curl access.

## Solutions

### Option 1: Use HTML Interface (Recommended)

The `blockchain-api.html` file includes CORS handling. Open it in your browser:
```bash
open blockchain-api.html
```

### Option 2: Configure CORS on Phala Node

You may need to configure CORS headers in your AvalancheGo node. However, since you're using a pre-built image, you might need to:

1. Update the node configuration to allow CORS
2. Or use a CORS proxy

### Option 3: Use Direct IP/Port Access

If Phala provides direct access, use:
- Direct IP and port (if available)
- Internal network endpoints

### Option 4: Browser Extension

Use a CORS browser extension temporarily for testing.

## Testing from Browser Console

Open browser console (F12) and try:

```javascript
fetch('https://6bb8f41d3f8d134aa90f2a1e88c6e789995ef0d1-9650.dstack-pha-gpu8.phala.network/ext/info', {
    method: 'POST',
    headers: {'Content-Type': 'application/json'},
    body: JSON.stringify({
        jsonrpc: '2.0',
        id: 1,
        method: 'info.getNodeVersion',
        params: {}
    })
})
.then(r => r.json())
.then(console.log)
.catch(console.error);
```

## Recommended: Use HTML Interface

The `blockchain-api.html` file handles CORS properly and provides a full interface.

