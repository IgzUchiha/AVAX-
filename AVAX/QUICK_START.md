# 🚀 Quick Start - Complete Deployment

## All-in-One Deployment

### 1️⃣ Push to DockerHub
```bash
./build-dockerhub.sh
```
Enter: `igz369`, `latest`, `y`

### 2️⃣ Deploy to Phala
```bash
./deploy-oracle-to-phala.sh
```
Upload `docker-compose-phala-oracle.yaml` to Phala dashboard.

### 3️⃣ Add Validator
```bash
./add-validator.sh
```
Enter your Phala endpoint when prompted.

### 4️⃣ Access Dashboard
```
https://your-phala-endpoint-5001.dstack-pha-gpu8.phala.network
```

---

## ✅ Done!

Your FUEL L1 node is now:
- ✅ Deployed on Phala
- ✅ Joining the network
- ✅ Added as validator
- ✅ Oracle API polling every second
- ✅ Dashboard showing real-time data

---

**See `COMPLETE_DEPLOYMENT.md` for detailed steps.**

