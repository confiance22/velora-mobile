# VELORA Android release guide

The release workflow builds signed split APKs plus a stable universal `velora.apk` from a version tag. The website links to the stable universal URL:

```
https://github.com/confiance22/velora-mobile/releases/latest/download/velora.apk
```

**The repository must be public** for visitors to download that asset without GitHub login. Private repositories return a login redirect for release assets.

## One-time repository setup

1. Create an empty public GitHub repository named `velora-mobile` under the `confiance22` account. Do not initialize it with a README.
2. In the local `mobile/` directory, initialize git and push the project:

```bash
git init -b main
git add .
git commit -m "feat: VELORA Android app"
git remote add origin https://github.com/confiance22/velora-mobile.git
git push -u origin main
```

If a remote already exists, replace `git remote add` with `git remote set-url origin ...`.

3. Add the GitHub Actions variable:
   - Repository → Settings → Secrets and variables → Actions → Variables → New repository variable
   - Name: `API_BASE_URL`
   - Value: `https://velora-backend.fly.dev/api`

4. Add four repository secrets (Settings → Secrets and variables → Actions → Secrets → New repository secret):
   - `ANDROID_KEYSTORE_BASE64` — base64 text of the release keystore
   - `KEYSTORE_PASSWORD` — keystore password
   - `KEY_ALIAS` — key alias, normally `velora`
   - `KEY_PASSWORD` — key password (may equal the keystore password)

## Generate the release keystore

Run locally, **outside git**, and store the file safely. Never commit `velora-release.jks` or `key.properties`.

```bash
keytool -genkey -v -keystore velora-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias velora
```

Modern `keytool` creates a PKCS12 keystore, which does **not** support a separate key password. Set `KEYSTORE_PASSWORD` and `KEY_PASSWORD` to the same value; otherwise signing fails with `Given final block not properly padded`.

On Windows PowerShell, Base64-encode it with:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\velora-release.jks")) | Set-Clipboard
```

On macOS/Linux:

```bash
base64 -i velora-release.jks | tr -d '\n' | pbcopy   # macOS
base64 -w 0 velora-release.jks                        # Linux
```

Paste the resulting single-line value into `ANDROID_KEYSTORE_BASE64`. Add these lines to `.gitignore` (already present in this project):

```
android/key.properties
android/app/*.jks
*.jks
```

## Create a release

1. Bump `version` in `pubspec.yaml`, for example `1.0.0+1`.
2. Commit the bump.
3. Tag and push:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The tag triggers `.github/workflows/release-apk.yml`. You can also run it manually from Actions → Build and Release APK → Run workflow.

The workflow will:

- run `flutter pub get`, `build_runner`, `flutter analyze`, and `flutter test`
- decode the keystore and create `key.properties` from secrets
- build release APKs with `--dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`
- build `--build-name` from the tag and `--build-number` from `github.run_number`
- rename outputs to `velora.apk`, `velora-arm64-v8a.apk`, `velora-armeabi-v7a.apk`, and `velora.apk.sha256`
- create a GitHub Release with generated notes and attach those files
- upload the same files as workflow artifacts

Find the download at:

```
https://github.com/confiance22/velora-mobile/releases/latest
```

Direct APK:

```
https://github.com/confiance22/velora-mobile/releases/latest/download/velora.apk
```

Checksum:

```
https://github.com/confiance22/velora-mobile/releases/latest/download/velora.apk.sha256
```

## Website configuration

In the frontend repository, set `.env.local` or deployment env vars:

```
VITE_GITHUB_REPO=confiance22/velora-mobile
VITE_APK_URL=https://github.com/confiance22/velora-mobile/releases/latest/download/velora.apk
```

See `frontend/docs/MOBILE_DOWNLOAD.md` for the website section details.

## Verification checklist before tagging

- `flutter analyze` is clean.
- `flutter test` passes.
- `flutter build apk --release` succeeds locally (a debug-signed build is fine; signing happens in Actions).
- `actionlint .github/workflows/*.yml` passes (or YAML parses if actionlint is unavailable).
- APK installs on Android 7+ and reaches `https://velora-backend.fly.dev/api` over HTTPS.
