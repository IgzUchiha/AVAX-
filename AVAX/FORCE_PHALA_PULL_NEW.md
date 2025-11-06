# Force Phala to Pull New Docker Image

Phala is still using the old cached image. Here's how to force it to pull the new one:

## Method 1: Use Version Tag (Recommended)

1. **Tag the new image with a version:**
   ```bash
   docker tag igz369/fuel-l1-node:latest igz369/fuel-l1-node:v1.0.2
   docker push igz369/fuel-l1-node:v1.0.2
   ```

2. **Update your docker-compose on Phala to use the version tag:**
   ```yaml
   services:
     fuel-l1-node:
       image: igz369/fuel-l1-node:v1.0.2  # Use version instead of latest
       platform: linux/amd64
       # ... rest of config
   ```

## Method 2: Force Pull in docker-compose

Add `pull_policy: always` to force Phala to always pull:

```yaml
services:
  fuel-l1-node:
    image: igz369/fuel-l1-node:latest
    platform: linux/amd64
    pull_policy: always  # Force pull every time
    # ... rest of config
```

## Method 3: Delete and Wait

1. **Delete the container completely on Phala**
2. **Wait 5-10 minutes** (let cache clear)
3. **Redeploy** (will pull fresh image)

## Method 4: Check Container Logs

On Phala dashboard, check container logs to see:
- What image it's using
- If it's actually pulling the new image
- Any error messages

Look for lines like:
```
Pulling image igz369/fuel-l1-node:latest
```

---

**Your new image was pushed at:** 2025-11-05T23:30:43 UTC

**Check if Phala pulled it:** Look at container logs or use a version tag.

