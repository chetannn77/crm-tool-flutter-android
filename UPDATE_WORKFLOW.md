# Future Update Push Workflow (4 Simple Steps)

Follow these 4 steps whenever you want to ship a new version of **CRM TOOL** to phones already running the app.

---

### Step 1 — Bump Version Numbers
Update the new version string (for example `1.0.1`) and increment the integer build number in:
1. [`pubspec.yaml`](pubspec.yaml) → `version: 1.0.1+2`
2. [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart) → `appVersion = '1.0.1'` and `buildNumber = 2`
3. [`android/app/build.gradle.kts`](android/app/build.gradle.kts) → `versionCode = 2` and `versionName = "1.0.1"`
4. [`version.json`](version.json) → update `"latestVersion": "1.0.1"`, `"android.latestVersion": "1.0.1"`, `"releasedAt"`, and `"changelog"`

---

### Step 2 — Run the 1-Command Build Script
From `C:\crm-tool-flutter-android`:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-update.ps1 -Version 1.0.1
```

This automatically reads your Supabase keys from `C:\harva-crm\.env` (never committed to Git), runs `flutter analyze` and `flutter test`, builds `app-release.apk`, and saves a copy to `releases\CRM-TOOL-v1.0.1.apk`.

---

### Step 3 — Publish the APK on GitHub Releases
1. Open your GitHub repository: `https://github.com/chetannn77/crm-tool-flutter-android/releases/new`
2. Create tag **`v1.0.1`** and title **`CRM TOOL v1.0.1`**.
3. Upload `build\app\outputs\flutter-apk\app-release.apk` (**keep the uploaded filename `app-release.apk`** so the `/releases/latest/download/app-release.apk` link in `version.json` always points to the newest release).
4. Click **Publish release**.

---

### Step 4 — Push `version.json` & Source to `main`
```powershell
git add -A
git commit -m "release: v1.0.1"
git push origin main
```

Once `version.json` is live on `main`, existing installs detect the update automatically on startup or via **Settings → Check Updates** and show a 1-tap **Download Update (APK)** button.
