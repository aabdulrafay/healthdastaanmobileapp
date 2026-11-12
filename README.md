# HealthDastaan Mobile App

> **Patient-facing mobile application** for the HealthDastaan interoperable Personal Health Record (PHR) and Mental Health ecosystem.

[![CI](https://github.com/aabdulrafay/HealthDastaanMobile/actions/workflows/ci.yml/badge.svg)](https://github.com/aabdulrafay/HealthDastaanMobile/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.44+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?logo=dart)](https://dart.dev)
[![style: very good analysis](https://img.shields.io/badge/style-very_good_analysis-B22C89.svg)](https://pub.dev/packages/very_good_analysis)

---

## 1. Project Overview

HealthDastaan is an interoperable Personal Health Record (PHR) platform featuring a dedicated mental health intelligence module.

- **Primary Users**: Patients (doctors access records primarily via the web clinician portal).
- **Architecture Principle**: The mobile client communicates **ONLY** with the NestJS backend REST API gateway (`/v1`). It never interfaces directly with PostgreSQL, MinIO, or Python/AI services.
- **Multilingual & RTL**: Full first-class internationalization for **English**, **Urdu** (with automatic RTL flipping and bundled Noto Nastaliq Urdu typography), and **Roman Urdu** (`ur_Latn`).
- **Cost & Licensing**: Built with 100% free, open-source tooling and libraries.

---

## 2. Architecture & Directory Map

The codebase follows a **feature-first clean layered architecture**, mirroring the backend's domain separation. Screens contain zero networking, direct storage, or business logic.

```
healthdastaanmobileapp/
├── .github/workflows/ci.yml       # GitHub Actions CI workflow
├── android/                       # Android native project (productFlavors: dev, staging, prod)
├── assets/
│   └── fonts/                     # Bundled Noto Nastaliq Urdu typeface
├── docs/
│   ├── BACKEND_LOCAL.md           # Local backend Docker Compose & emulator connectivity guide
│   ├── SECURITY_DECISIONS.md      # Unified Architecture & Security Decision Records (ADRs & SDRs)
│   └── MobileApp_Full_Details&Current_State.md# Mobile application current state documentation
├── env/
│   ├── dev.example.json           # Template for dev environment (uses 10.0.2.2:3000)
│   ├── staging.example.json       # Template for staging QA environment
│   └── prod.example.json          # Template for production environment
├── ios/                           # iOS native project (schemes & xcconfig for dev, staging, prod)
├── lib/
│   ├── main.dart                  # Application entry point with ProviderScope
│   ├── app/
│   │   ├── app.dart               # HealthDastaanApp root widget (theme, router, error boundary)
│   │   ├── router/app_router.dart # GoRouter declaration (tabs + subroutes)
│   │   └── theme/app_theme.dart   # Material 3 light healthcare theme & Urdu font selector
│   ├── core/
│   │   ├── config/                # Environment handling (--dart-define-from-file)
│   │   ├── error/                 # Typed AppException domain hierarchy
│   │   ├── l10n/                  # gen-l10n config, ARB files (en, ur, ur_Latn), and helpers
│   │   ├── network/               # Dio client, X-Request-Id interceptor, auth interceptor, error mapper
│   │   ├── storage/               # SecureStorage interface, FlutterSecureStorage, TokenStorage
│   │   └── utils/                 # Global error boundary, offline banner overlay
│   └── features/
│       ├── auth/                  # Authentication module (domain, data, application, presentation stubs)
│       ├── home/                  # 5-tab persistent bottom navigation shell and placeholder tabs:
│       │                          #   1. Home (System Overview & Status link)
│       │                          #   2. Book of Life
│       │                          #   3. Mental Health
│       │                          #   4. Doctors
│       │                          #   5. Profile
│       └── status/                # Live end-to-end connectivity verification (GET /v1/health)
├── Makefile                       # Developer workflow automation commands
├── pubspec.yaml                   # Dependencies, asset registrations, and font families
└── test/                          # Unit, widget, and golden-free smoke tests
```

---

## 3. Environment Flavors

Three flavors are supported across Android and iOS:

| Flavor | Environment | Android App ID | iOS Bundle ID | App Name | Backend URL |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`dev`** | Local Development | `com.healthdastaan.app.dev` | `com.healthdastaan.app.dev` | HealthDastaan Dev | `http://10.0.2.2:3000/v1` (Android Emulator) |
| **`staging`** | Staging / QA | `com.healthdastaan.app.staging` | `com.healthdastaan.app.staging` | HealthDastaan Staging | `https://staging-api.healthdastaan.com/v1` |
| **`prod`** | Production | `com.healthdastaan.app` | `com.healthdastaan.app` | HealthDastaan | `https://api.healthdastaan.com/v1` |

---

## 4. Local Setup & Running Flavors

### Step 1: Copy Environment Configs
```bash
cp env/dev.example.json env/dev.json
cp env/staging.example.json env/staging.json
cp env/prod.example.json env/prod.json
```

> **Note on Emulator IP**:
> - Android emulator accesses the host machine at `http://10.0.2.2:3000/v1`.
> - iOS simulator accesses the host machine at `http://localhost:3000/v1`.
> - Physical device accesses the host via your LAN IP (e.g. `http://192.168.1.100:3000/v1`).
> See [docs/BACKEND_LOCAL.md](docs/BACKEND_LOCAL.md) for complete details.

### Step 2: Run Using Flutter CLI or Make

```bash
# Development flavor
flutter run --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json
# Or using make:
make run-dev

# Staging flavor
flutter run --flavor staging -t lib/main.dart --dart-define-from-file=env/staging.json
# Or using make:
make run-staging

# Production flavor
flutter run --flavor prod -t lib/main.dart --dart-define-from-file=env/prod.json
```

On Windows without `make`, use the included PowerShell script:
```powershell
.\scripts\tasks.ps1 run-dev
```

---

## 5. Code Generation, Localization & Analysis

```bash
# Generate Freezed and JsonSerializable models
dart run build_runner build --delete-conflicting-outputs
# or: make gen

# Generate localization files from ARB files
flutter gen-l10n
# or: make l10n

# Run static analysis (Strict Very Good Analysis rules)
flutter analyze
# or: make lint

# Run all test suites
flutter test
# or: make test
```

---

## 6. How to Add a New Feature Folder

When introducing a new feature module (e.g., `features/records`):

1. **Create the layered directory structure**:
   ```
   lib/features/records/
   ├── domain/        # Freezed models, business entities, value objects
   ├── data/          # Repositories calling Dio client or local cache
   ├── application/   # Riverpod AsyncNotifiers / state controllers
   └── presentation/  # Flutter widgets, screens, and components
   ```
2. **Rule: No API logic in UI**:
   - `presentation` screens should only watch Riverpod providers.
   - `application` controllers interact with `data` repositories.
   - `data` repositories use `dioProvider` from `lib/core/network/dio_client.dart`.
3. **Strings**: Add all UI strings to `lib/core/l10n/arb/app_en.arb`, `app_ur.arb`, and `app_ur_Latn.arb`, then run `flutter gen-l10n`.
4. **Navigation**: Register new screen routes in `lib/app/router/app_router.dart`.
5. **Testing**: Add matching tests in `test/features/records/`.

---

## 7. Security & Secrets Hygiene

To prevent accidental credential leaks into version control:
- **Never commit `.env` or real `env/*.json` files**: Real environment files are strictly gitignored via `.gitignore`.
- **Never commit keystores or certificates**: `*.jks`, `*.keystore`, `*.p12`, `*.key`, and `key.properties` are gitignored.
- **Never commit Firebase / Cloud configuration**: `google-services.json`, `GoogleService-Info.plist`, and `lib/firebase_options.dart` are gitignored.

### How to Supply Keystores & Production Credentials Locally
1. Place your release keystore outside the repository or in `android/app/` under an ignored name.
2. Create `android/key.properties`:
   ```properties
   storePassword=<PASSWORD>
   keyPassword=<PASSWORD>
   keyAlias=<ALIAS>
   storeFile=<PATH_TO_KEYSTORE>
   ```
3. For CI environments, supply credentials via GitHub Secrets (e.g., `ANDROID_KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`).

---

## Security Architecture & Policies
All developers and agents must read and strictly adhere to [docs/SECURITY_DECISIONS.md](docs/SECURITY_DECISIONS.md) before making changes touching auth, network, storage, permissions, builds, or health data.
