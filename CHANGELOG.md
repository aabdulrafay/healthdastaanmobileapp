> Status: Current | Last updated: 2026-12-13

# Mobile changelog

## 2026-12-13

- Added Git hooks in `.githooks/`, hook setup scripts and the Commit Policy workflow, which reject automatic tool attribution, tool co-author trailers and unknown identities in new commits.
- Turned off automatic commit attribution in the shared editor and assistant settings, and pointed the assistant instruction files to `AGENTS.md`.

## 2026-12-12

- Add dual-channel verification, profile completion guidance and inline duplicate registration messages.
- Add password-confirmed Android CNIC reveal, clinical record actions, locked profile change requests and test-mode appointment checkout.
- Use the bilingual backend error catalogue, active practitioner reference choices and documented vital and fee limits.
- Make release transport policy explicit and record remaining mobile acceptance checks.

## 2026-12-09

- Recorded the Authorship guidance and standardized pull request template.

## 2026-12-08

- Added refinement-phase rules to `AGENTS.md` and a `CLAUDE.md` pointer; updated the documentation index.
- Matched the Doctor and patient registration link colours on sign-in.
- Used Doctor terminology in sign-in and Doctor registration copy in both languages.
- Kept appointment times and the PKT marker in reading order in Urdu.

## 2026-12-07

- Implemented M7-2 Appointments & Scheduling (`UC-13..UC-18`):
  - Added patient doctor profile & free slot browsing grouped by day in `Asia/Karachi` with Day/Night bands and `Rs 1,500` / `1,500 روپے` fee formatting, required visit reason, and booking confirmation dialog (`/doctors/:id`).
  - Added Patient `My appointments` (`/appointments`) with Upcoming/Past views, `AppStatusChip`, and confirmation + reason-required cancellation before start time.
  - Added Doctor `My schedule` (`/doctor/schedule`) with single & bulk PKT interval slot creation (`slots[]`), free slot listing & deletion, Doctor `Appointments` (`/doctor/appointments`) with complete-after-start (`POST /v1/appointments/:id/complete`) and cancel, and Doctor Day/Night fee editing (`/doctor/fees`, `PATCH /v1/practitioners/me`).
  - Mapped `SLOT_OVERLAP`, `SLOT_ALREADY_BOOKED`, `APPOINTMENT_NOT_CANCELLABLE`, and `APPOINTMENT_NOT_COMPLETABLE` in `ErrorMapper` / `localizedError` with paired English and Urdu (RTL) ARB strings, and added contract model and widget tests.
- Added the backend Book of Life timeline with type filters, source attribution, document access and a localized unrecorded blood type (DEF-HIGH-14).

- Implemented in-memory clinical document viewer (`DEF-HIGH-31`): added `PhrRemoteDataSource.downloadDocument`, decoded UTF-8 JSON error payloads on binary `DioException` responses in `ErrorMapper`, built `DocumentViewerScreen` (`pdfrx` PDF viewer + `InteractiveViewer` image viewer with zero disk PHI storage), and wired document card navigation from `DocumentsListScreen`.
- Fixed cached-session authorization bypass (`DEF-HIGH-05`): `AuthRepositoryImpl.getCurrentUser()` now clears auth tokens and cached user JSON (via `TokenStorage.clearAuthSession()`, preserving `applicationToken`) on `401`/`403`/`404` or corrupted session data, restricting cached fallback strictly to offline `NetworkException` with intact tokens.
- Added Linux golden reference baselines for `design_system_golden_test.dart`, `--delete-conflicting-outputs` on CI `build_runner` steps, and golden-failure artifact upload so `Unit & Widget Tests` passes on both Windows and Ubuntu CI runners.
- Completed the remaining auth, profile, record, shared-patient and audit label mappings. Recorded device accessibility checks for S2-6 and U4.

- Continued the U2 pass across auth, PHR, consent, status and profile with paired Urdu and English copy, shared form fields and catalogue statuses.
- Added retryable consent confirmations with required reasons, localized consent dates and additional RTL widget coverage.

## 2026-12-06

- Applied shared spacing and radius tokens, accessible retry and loading states, and catalogue consent statuses.
- Localized onboarding, mental health screening and audit copy, and added light and dark component goldens.
- Masked displayed identifiers and removed sample health figures from overview cards.

- Wired restricted practitioner application sessions and evidence upload.
- Added shared theme tokens, bundled fonts and localized API error messages.
- Updated document selection, vital presets, startup configuration and the FHIR view.

## 2026-12-05

- `0d49e78` Aligned the mobile client with backend contracts and UC-01 through UC-12.
- `e4da815` Pinned Flutter 3.44.8 in CI and adjusted deprecation lint handling.
- `2880454` Merged main into development.
- Updated mobile architecture and security docs, renamed the local-development guide, and archived the previous state report.

- Added documentation update rules, a pull request checklist, and offline Markdown link CI. Reconciled the historical documentation with current guidance.

- Verified the documentation branch deployment checks and aligned CI with the documented test isolation and build configuration.
