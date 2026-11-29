# VELORA Android app

Flutter Android client for the deployed VELORA backend.

- Package: `com.velora.app`
- Default API: `https://velora-backend.fly.dev/api`
- Backend contract: [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md)
- Release setup: [`docs/RELEASING.md`](docs/RELEASING.md)

## Prerequisites

- Flutter stable (Dart 3)
- Android SDK with API 24+ platform and build tools
- Java 17

## Local development

```bash
flutter pub get
dart run build_runner build
flutter analyze --fatal-infos --fatal-warnings
flutter test
flutter run --dart-define=API_BASE_URL=https://velora-backend.fly.dev/api
```

`API_BASE_URL` must be an HTTPS URL. It defaults to the deployed backend when omitted.

## Android release build

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://velora-backend.fly.dev/api
```

For a signed build, create `android/key.properties` locally (never commit it) as described in
[`docs/RELEASING.md`](docs/RELEASING.md).

## Branding assets

Launcher and splash images are generated from the VELORA mark:

```bash
node tools/generate_brand_assets.mjs
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

Generated native outputs are committed; the generator is only needed when changing the brand mark.
