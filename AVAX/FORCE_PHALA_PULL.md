# Force Phala to Pull New Docker Image

If Phala is still using the old cached image, you need to force it to pull the new one.

## Option 1: Use a Version Tag (Recommended)

Update your `docker-compose-phala.yml` to use a version tag instead of `latest`:

```yaml
services:
  fuel-l1-node:
    image: igz369/fuel-l1-node:v1.0.1  # Use version tag instead of latest
    platform: linux/amd64
    # ... rest of config
```

Then rebuild and push with that tag:
```bash
docker buildx build --platform linux/amd64 --tag igz369/fuel-l1-node:v1.0.1 --push .
```

## Option 2: Force Pull in docker-compose

Add `pull: always` to force Phala to pull:

```yaml
services:
  fuel-l1-node:
    image: igz369/fuel-l1-node:latest
    platform: linux/amd64
    pull_policy: always  # Force pull latest image
    # ... rest of config
```

## Option 3: Delete and Redeploy

1. Delete the container on Phala
2. Wait a few minutes
3. Redeploy (will pull fresh image)

---

**After updating, redeploy on Phala and wait 1-2 minutes for bootstrap.**

