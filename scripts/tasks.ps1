param (
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet("run-dev", "run-staging", "run-web", "build-apk-dev", "test", "lint", "gen", "l10n", "clean")]
    [string]$Task
)

switch ($Task) {
    "run-web" {
        flutter run -d chrome -t lib/main.dart --dart-define-from-file=env/dev.json
    }
    "run-dev" {
        flutter run --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json
    }
    "run-staging" {
        flutter run --flavor staging -t lib/main.dart --dart-define-from-file=env/staging.json
    }
    "build-apk-dev" {
        flutter build apk --debug --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json
    }
    "test" {
        flutter test
    }
    "lint" {
        flutter analyze
    }
    "gen" {
        dart run build_runner build --delete-conflicting-outputs
    }
    "l10n" {
        flutter gen-l10n
    }
    "clean" {
        flutter clean
        flutter pub get
    }
}
