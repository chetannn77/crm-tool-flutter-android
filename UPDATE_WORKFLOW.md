# Unified Android (`.apk`) + Windows (`.exe`) Release Workflow

Follow this **Zero-404** sequence whenever shipping a new **CRM TOOL** release so existing Android phones and Windows desktops update cleanly in-place without losing local SQLite data.

---

## Step 1 — Bump Version Numbers

Increment the semver version (for example `1.2.0`) and strictly increment the integer build / version code (for example `3`) in:

1. [`pubspec.yaml`](pubspec.yaml) → `version: 1.2.0+3`
2. [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart) → `appVersion = '1.2.0'`, `buildNumber = 3`
3. [`android/app/build.gradle.kts`](android/app/build.gradle.kts) → `versionCode = 3`, `versionName = "1.2.0"`
   *(Never change `applicationId = "com.crmtool.app"` or the release signing certificate.)*
4. [`windows/runner/Runner.rc`](windows/runner/Runner.rc) → `VERSION_AS_NUMBER 1,2,0,3`, `VERSION_AS_STRING "1.2.0"`

Update [`CHANGELOG.md`](CHANGELOG.md) with release notes.

---

## Step 2 — Run the Unified Build Script

From `C:\CRM-TOOL`:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-update.ps1 `
  -Version 1.2.0 `
  -EnvPath "C:\harva-crm\.env"
```

The script:
1. Reads `SUPABASE_URL` / `SUPABASE_ANON_KEY` (or `VITE_`-prefixed keys) **read-only** from `-EnvPath` (default `C:\harva-crm\.env`).
2. Runs `flutter analyze lib test` and `flutter test -r expanded`.
3. Builds the signed Android release APK → `releases\CRM-TOOL-v1.2.0.apk`.
4. Builds the Windows x64 release bundle → `releases\CRM-TOOL-Windows-v1.2.0-portable.zip`.
5. Compiles the Inno Setup 6 installer → `releases\CRM-TOOL-Setup-v1.2.0.exe`.
6. Prints exact byte sizes and lowercase SHA-256 checksums for every artifact.

> Keep `releases\` local and gitignored — never commit installers to Git.

---

## Step 3 — Push Source Changes First

Commit and push code/doc changes to `main` **before** updating `version.json`:

```powershell
git add <explicit files>
git commit -m "feat: release CRM TOOL v1.2.0"
git push origin main
```

---

## Step 4 — Publish GitHub Release Assets

Create a temporary copy named **exactly** `app-release.apk` (required so `/releases/latest/download/app-release.apk` remains valid for installed phones) and publish via `gh`:

```powershell
New-Item -ItemType Directory -Force -Path .\releases\_upload | Out-Null
Copy-Item .\releases\CRM-TOOL-v1.2.0.apk .\releases\_upload\app-release.apk -Force

gh release create v1.2.0-stable `
  -R chetannn77/crm-tool-flutter-android `
  --target main `
  --title "CRM TOOL v1.2.0 (Android + Windows)" `
  --notes-file <notes.md> `
  --latest `
  .\releases\_upload\app-release.apk `
  .\releases\CRM-TOOL-Setup-v1.2.0.exe `
  .\releases\CRM-TOOL-Windows-v1.2.0-portable.zip

Remove-Item .\releases\_upload -Recurse -Force
```

---

## Step 5 — Verify HTTP 200 on All Assets

```powershell
@(
  "https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/app-release.apk",
  "https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/CRM-TOOL-Setup-v1.2.0.exe",
  "https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/CRM-TOOL-Windows-v1.2.0-portable.zip"
) | ForEach-Object {
  $r = Invoke-WebRequest -Uri $_ -Method Head -MaximumRedirection 10 -UseBasicParsing
  "{0} | {1} bytes | {2}" -f $r.StatusCode, $r.Headers["Content-Length"], $_
}
```

---

## Step 6 — Update & Push `version.json` Last

Only after Step 5 reports **HTTP 200** for every asset, update [`version.json`](version.json) with:
- Backward-compatible top-level `"latestVersion"`, `"apkUrl"`, and nested `"android"` object
- `"apkSha256"`, `"windowsVersion"`, `"windowsUrl"`, `"windowsPortableUrl"`, `"windowsSha256"`, nested `"windows"` object, `"releasedAt"`, and `"changelog"`

```powershell
git add version.json
git commit -m "release: bump version.json to v1.2.0"
git push origin main
```

Existing Android (`v1.0.0+`) and Windows (`v1.1.0+`) installs detect the release via **Settings → Check Updates** and upgrade in-place cleanly.
