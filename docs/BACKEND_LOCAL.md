# HealthDastaan Local Backend Setup Guide

This guide explains how to spin up the local NestJS backend stack and connect the HealthDastaan Flutter mobile app to it.

---

## 1. Architecture Context

HealthDastaan Patient Mobile App talks **ONLY** to the NestJS REST API (`/v1`).
- The mobile app never communicates directly with PostgreSQL, MinIO object storage, or Python/AI microservices.
- All requests flow through the backend gateway:
  - Local Dev API Base: `http://localhost:3000/v1` (host machine)
  - Production Host: `https://api.healthdastaan.com/v1`

---

## 2. Starting the Backend Stack

In the `HealthDastaanBackend` repository:

```bash
# Clone and navigate to backend repo
git clone https://github.com/aabdulrafay/HealthDastaanBackend.git
cd HealthDastaanBackend

# Ensure environment variables are configured
cp .env.example .env

# Spin up Postgres, MinIO, Redis, AI service, and NestJS API
docker compose up --build
```

Verify backend health in your browser or curl:
```bash
curl http://localhost:3000/v1/health
```
Expected response:
```json
{
  "status": "ok",
  "info": {
    "database": { "status": "up" },
    "ai": { "status": "up" }
  }
}
```

---

## 3. Connecting the Flutter Mobile App to Local Backend

Different mobile environments require different IP addresses to route to your host machine:

| Client Target | Host IP in `env/dev.json` | Notes |
| :--- | :--- | :--- |
| **Android Emulator** | `http://10.0.2.2:3000/v1` | `10.0.2.2` is Android emulator alias for host loopback `127.0.0.1` |
| **iOS Simulator** | `http://localhost:3000/v1` | iOS simulator shares host network stack directly |
| **Physical Device (USB / Wi-Fi)** | `http://<YOUR_LAN_IP>:3000/v1` | e.g. `http://192.168.1.100:3000/v1` (ensure device & PC share same Wi-Fi) |

### Setting Up Your Local `env/dev.json`

Create `env/dev.json` from the example template:
```bash
cp env/dev.example.json env/dev.json
```

For Android Emulator (default):
```json
{
  "API_BASE_URL": "http://10.0.2.2:3000/v1",
  "ENV_NAME": "dev"
}
```

For iOS Simulator:
```json
{
  "API_BASE_URL": "http://localhost:3000/v1",
  "ENV_NAME": "dev"
}
```

---

## 4. Android Cleartext HTTP Policy

Android 9.0 (API level 28) and above blocks unencrypted cleartext HTTP traffic by default.

In this project:
- **Dev flavor and Debug builds**: Cleartext traffic is allowed via `android:usesCleartextTraffic="true"` configured in `android/app/src/dev/AndroidManifest.xml` and `android/app/src/debug/AndroidManifest.xml`.
- **Production release builds**: Strict HTTPS is enforced; cleartext traffic is explicitly prohibited.

---

## 5. End-to-End Verification

1. Start your local backend using Docker Compose.
2. Launch the Flutter app in development flavor:
   ```bash
   flutter run --flavor dev --dart-define-from-file=env/dev.json
   ```
3. In the app:
   - On the Home tab or Profile tab, tap **System Status**.
   - The Status screen will issue `GET /v1/health` and display **Operational** for:
     - NestJS REST Core
     - PostgreSQL Database
     - AI Health Service
