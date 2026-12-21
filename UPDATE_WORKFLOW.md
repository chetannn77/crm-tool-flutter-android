# Unified Android (.apk) + Windows (.exe) Release Workflow

Follow these steps whenever shipping a new **CRM TOOL** release to existing Android phones and Windows desktops.

---

### Step 1 — Bump Version Numbers
Update version string (e.g. `1.1.0`) and increment the integer build/version code (`2`) in:
1. [`pubspec.yaml`](pubspec.yaml) → `version: 1.1.0+2`
2. [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart) → `appVersion = '1.1.0'`, `buildNumber = 2`
3. [`android/app/build.gradle.kts`](android/app/build.gradle.kts) → `versionCode = 2`, `versionName = "1.1.0"` (**never** change `applicationId` or signing certificate!)
4. [`windows/runner/Runner.rc`](windows/runner/Runner.rc) → `VERSION_AS_NUMBER 1,1,0,2`, `VERSION_AS_STRING "1.1.0"`

---

### Step 2 — Run the 1-Command Dual-Platform Build Script
From `C:\crm-tool-flutter-android`:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-update.ps1 -Version 1.1.0
```

This script reads Supabase credentials read-only from `C:\harva-crm\.env` (never committed to Git), runs `flutter analyze` and `flutter test`, builds BOTH Android & Windows release bundles, creates:
- `releases\CRM-TOOL-v1.1.0.apk`
- `releases\CRM-TOOL-Windows-v1.1.0-portable.zip`
- `releases\CRM-TOOL-Setup-v1.1.0.exe` (via Inno Setup 6)

and prints exact file sizes and SHA-256 checksums.

---

### Step 3 — Publish Release Assets FIRST (Zero-404 Order)
Upload to GitHub Release tag (e.g. `v1.1.0-stable`):
1. `app-release.apk` (**exact filename required** for existing phones using `/releases/latest/download/app-release.apk`)
2. `CRM-TOOL-Setup-v1.1.0.exe`
3. `CRM-TOOL-Windows-v1.1.0-portable.zip`

Verify all three `/releases/latest/download/...` URLs return **HTTP 200**.

---

### Step 4 — Update, Commit & Push `version.json`
Update [`version.json`](version.json) keeping backward-compatible `"latestVersion"` + `"apkUrl"` alongside `"apkSha256"`, `"windowsVersion"`, `"windowsUrl"`, `"windowsPortableUrl"`, `"windowsSha256"`, and `"changelog"`, then push to `main`.

Existing Android v1.0.0+ and Windows v1.1.0+ installs detect updates automatically via **Settings → Check Updates** and install in-place without wiping local SQLite data.
