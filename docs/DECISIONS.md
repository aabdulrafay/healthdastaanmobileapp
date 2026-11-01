# Architectural Decisions & Records (ADR)

This document tracks technical decisions made during the foundation setup of the HealthDastaan Flutter mobile application.

---

## ADR 001: Feature-First Clean Layer Architecture

- **Context**: The app needs scalable separation of concerns across multiple health modules (PHR, Book of Life, Mental Health, Doctor consultations).
- **Decision**: Adopt a feature-first architecture matching backend layering:
  - `presentation`: UI widgets, screens, and view logic only. **Screens contain zero network or storage logic.**
  - `application`: Riverpod Notifiers/Controllers orchestrating state and use cases.
  - `data`: Repositories and data sources interacting with Dio or Secure Storage.
  - `domain`: Pure Dart entities and models (Freezed, JsonSerializable).
- **Consequences**: Easy feature isolation, testability via mocked interfaces, and consistent onboarding across the team.

---

## ADR 002: Package Identifier and Project Naming

- **Context**: Android and iOS require unique identifiers with flavor separation.
- **Decision**:
  - Base Application ID: `com.healthdastaan.app`
  - Dev Flavor ID: `com.healthdastaan.app.dev`
  - Staging Flavor ID: `com.healthdastaan.app.staging`
  - Dart Package Name: `healthdastaan` in `pubspec.yaml` so imports are scoped cleanly (`package:healthdastaan/...`).

---

## ADR 003: Environment Handling via `--dart-define-from-file`

- **Context**: Need distinct settings for local development (10.0.2.2/localhost), staging QA, and production.
- **Decision**: Use Flutter's native `--dart-define-from-file` flag pointing to `env/dev.json`, `env/staging.json`, and `env/prod.json`.
- **Security Rule**: Real `.json` configuration files are gitignored. Only `*.example.json` templates are committed.
- **Emulator Mapping**: Documented `http://10.0.2.2:3000/v1` as the default Android emulator host alias.

---

## ADR 004: Multilingual Support (English, Urdu, Roman Urdu) and RTL

- **Context**: HealthDastaan targets Pakistani patients requiring Urdu, English, and Roman Urdu.
- **Decision**:
  - English: `en` (LTR)
  - Urdu: `ur` (RTL with Noto Nastaliq Urdu font)
  - Roman Urdu: `ur_Latn` (Urdu in Latin script, LTR)
  - Typography: Noto Nastaliq Urdu bundled in `assets/fonts/` and applied **only** when active locale is Urdu (`ur` with non-Latin script).
  - ARB files: Generated locally via `l10n.yaml` into `lib/core/l10n/generated/`.

---

## ADR 005: Backend Error Mapping

- **Context**: NestJS backend outputs errors conforming to `{ statusCode, errorCode, message, requestId }`.
- **Decision**: Implemented `ErrorMapper` converting `DioException` and backend error JSON into typed `AppException` subclasses (`ApiException`, `UnauthorizedException`, `NotFoundException`, `ServerException`, `NetworkException`).
- **Request Tracing**: `RequestIdInterceptor` generates a UUID v4 `X-Request-Id` for every request, preserved in error payloads.

---

## ADR 006: Android Cleartext HTTP Security

- **Context**: Local backend runs on HTTP (`http://10.0.2.2:3000`), but Android blocks cleartext by default.
- **Decision**: Allowed cleartext traffic exclusively in `android/app/src/dev/AndroidManifest.xml` and `android/app/src/debug/AndroidManifest.xml`. Production release builds enforce HTTPS without exceptions.

---

## Security Architecture & Decisions
For comprehensive mobile security policies, data classification levels, non-negotiable architectural rules, threat mitigation matrices, and release checklists, see [SECURITY_DECISIONS.md](./SECURITY_DECISIONS.md).
