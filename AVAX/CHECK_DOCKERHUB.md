# How to Check if Your Image is on DockerHub

## Method 1: DockerHub Website (Easiest)

Visit your repository page:
```
https://hub.docker.com/r/igz369/fuel-l1-node
```

You'll see:
- ✅ Image exists - shows tags, size, last updated
- ❌ 404 error - image doesn't exist yet

## Method 2: Docker CLI - Pull Test

```bash
# Try to pull (won't download if you already have it)
docker pull igz369/fuel-l1-node:latest

# Check if it exists
docker images | grep fuel-l1-node
```

## Method 3: Docker Manifest Inspect

```bash
# Check if image exists on DockerHub
docker manifest inspect igz369/fuel-l1-node:latest
```

## Method 4: Check via curl (if public)

```bash
curl -s https://hub.docker.com/v2/repositories/igz369/fuel-l1-node/tags/ | python3 -m json.tool
```

## What to Look For

✅ **Image exists** if you see:
- Tags list (latest, v1.0.1, etc.)
- Image size
- Last updated timestamp
- Pull count

❌ **Image doesn't exist** if you see:
- 404 Not Found
- "repository not found"
- Empty tags list

---

**Your image**: `igz369/fuel-l1-node:latest`

**Check now**: https://hub.docker.com/r/igz369/fuel-l1-node

