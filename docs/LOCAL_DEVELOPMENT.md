> Status: Current | Last updated: 2026-12-05

# Mobile local development

From the sibling backend checkout, configure its local environment from the example and run `docker compose up --build`. Backend Compose defines PostgreSQL, MinIO, an AI service and the NestJS backend. Check `http://localhost:3000/v1/health` before launching the app.

Copy [dev.example.json](../env/dev.example.json) to `env/dev.json` if a local config is needed. Set `ENV_NAME` to `dev` and `API_BASE_URL` to `http://10.0.2.2:3000/v1` on an Android emulator or `http://localhost:3000/v1` on an iOS simulator. Use a trusted HTTPS endpoint on a physical device.

```powershell
flutter pub get
flutter run --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json
```

Sign in to the local app and open **Profile → Status** to see the health probe. See the [backend operations docs](https://github.com/aabdulrafay/healthdastaanbackend/blob/development/docs/README.md) and [mobile deployment](DEPLOYMENT.md).
