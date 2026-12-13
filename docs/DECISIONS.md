> Status: Current | Last updated: 2026-12-13

# Mobile decisions

[Security decisions](SECURITY_DECISIONS.md) is the mobile architecture and security decision register. Its implemented decisions cover feature-first layering, Dart define configuration, English/Urdu localization, typed API errors, secure session storage and GoRouter auth redirects. The register records the pending explicit Android storage option.

## C1 server contracts

- The mobile router uses the active profile status and missing fields returned by the backend. Continuing later defers the initial reminder for that session. A profile-dependent action denied by the server opens the completion screen again.
- The mobile app shows test checkout only when the public feature catalogue enables payments. The backend determines the fee, hold expiry and payment result.
- The mobile client uses published vital constraints for input validation. Clinical warning bands and reference seeds require approval before activation.

## 2026-12-13: Human-only commit authorship

Commits are authored by the human developers listed in `.githooks/allowed-identities.txt`. Coding tools do not commit, push or add co-author trailers on their own. Local hooks and the Commit Policy workflow enforce this for new commits only; existing history is left as it is. Details: [Git authorship governance](GIT_GOVERNANCE.md).
