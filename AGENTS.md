# AGENTS.md — Developer & AI Agent Handoff Guide

This document is the single source of truth for any developer or AI agent working in **CRM TOOL** (`chetannn77/crm-tool-flutter-android`).

---

## 1. Exact Scope

- **Supported targets ONLY:** **Android (`.apk`)** and **Windows x64 (`.exe`)**.
- **Do NOT add or optimize for a Web target.**
- **Local PC workspace layout (after organization):**
  - This repo: `C:\CRM-TOOL` (GitHub slug remains `chetannn77/crm-tool-flutter-android` so live release and `version.json` URLs never break)
  - Separate private repo holding `.env`: `C:\harva-crm` (never nest inside this repo; never push or commit its contents here)

---

## 2. Tech Stack & Architecture Map

- **Framework:** Flutter `3.44.x` / Dart `3.12.x` (`sdk: ^3.12.2`), Material 3 monochrome/slate/cobalt theme
- **Local DB:** Drift SQLite (`sqlite3` native assets)
- **Cloud Sync:** Supabase (`supabase_flutter`) — Auth, PostgREST, Realtime (`postgres_changes`)
- **Desktop:** `window_manager`, `screen_retriever`, `tray_manager`, Win32 single-instance mutex
- **Updates:** HTTPS manifest (`version.json`) + streaming download + SHA-256 verification + native installer launch

### Key Files

| Area | File | Responsibility |
| --- | --- | --- |
| Config | `lib/core/config/app_config.dart` | Version (`appVersion`, `buildNumber`), `dart-define` keys, Windows AppUserModelID/GUID |
| State | `lib/state/crm_controller.dart` | Workspace lifecycle, sync orchestration, Realtime hook, focus/resume sync, update check |
| Local DB | `lib/data/local/app_database.dart` | Drift tables (`schemaVersion => 1`), platform DB path, additive-only `MigrationStrategy` |
| Sync & Realtime | `lib/data/sync/sync_engine.dart` | `SyncEngine` FIFO outbox, `HarvaSupabaseSyncGateway`, `HarvaSchemaAdapter`, `RealtimeDebouncer`, `SupabaseRealtimeBridge` |
| Updater | `lib/services/update_service.dart` | Semver check, legacy v1.0.0 & dual-platform v1.1.0 parsing, SHA-256 check, APK/Windows launch |
| Update UI | `lib/ui/widgets/update_dialog.dart` | In-app download progress bar, checksum verification status, installer launch & browser fallback |
| Desktop Shell | `lib/services/desktop_shell_service.dart` | Window size/pos/maximized persistence (min `1100×700`), tray icon/menu/tooltip, 60s toast reminders, clean quit |
| Secure Storage | `lib/services/secure_kv_store.dart` | `SafeSecureKVStore` wrapping `FlutterSecureStorage` with `EncryptedFileKVStore` fallback |
| App Lock | `lib/services/app_lock_service.dart` | Salted SHA-256 PIN lock, 5-attempt cooldown, Android-only biometrics guard |
| Notifications | `lib/services/notification_service.dart` | Android channels + Windows toast init (`groupName`), in-app banner fallback |
| PDF & Backup | `lib/services/pdf_statement_service.dart`, `lib/services/backup_service.dart` | Android share sheet vs Windows native Save As dialog + Open File/Folder |
| UI Shell | `lib/ui/screens/home_shell.dart` | Mobile bottom `NavigationBar` (`< 900px`), collapsible desktop sidebar (`>= 900px`), keyboard shortcuts |
| Android Bridge | `android/app/src/main/kotlin/com/crmtool/app/crm_tool/MainActivity.kt` | `MethodChannel("com.crmtool.app/installer")` using `FileProvider` & `canRequestPackageInstalls()` |
| Android Manifest | `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/file_paths.xml` | `REQUEST_INSTALL_PACKAGES` permission & `FileProvider` paths (`updates/`) |
| Windows Runner | `windows/runner/main.cpp`, `windows/runner/flutter_window.cpp`, `windows/runner/Runner.rc` | Named single-instance mutex, restore-on-second-launch message, `CRM TOOL` product metadata |
| Build & Setup | `scripts/build-update.ps1`, `installer/crm_tool.iss` | Unified APK + Windows bundle + ZIP + Inno Setup 6 installer script |

---

## 3. Non-Negotiable Technical Constraints

1. **Shared Supabase Schema Compatibility (Zero Destructive SQL)**
   - Keep `HarvaSupabaseSyncGateway`, `HarvaSchemaAdapter`, and `RemoteBackendKind.harvaShared` intact.
   - Preserve graceful skips on optional settings table (`42501`, `403`, `42P01`, `PGRST205`) and additive deal column downgrades (`42703`, `PGRST204`, `42501`, `403`).
   - Keep strict separation between true JWT/auth expiry (`401`, `PGRST301`, `PGRST302`, `PGRST303`) and Postgres table/permission errors (`42501`, `403`, `42P01`, `PGRST205`) in `ContactUtils.friendlyError`.
   - Keep pre-sync JWT refresh (`_ensureValidSupabaseSession`) before syncing.

2. **Secrets & Repo Hygiene**
   - Never hardcode Supabase URLs, project IDs, anon keys, service keys, tokens, or keystore passwords anywhere in tracked source, docs, tests, or CI workflows.
   - Always inject `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `--dart-define` from an external `.env` file (`-EnvPath "C:\harva-crm\.env"`).
   - Never commit `.env`, `*.jks`, `*.keystore`, `android/key.properties`, `harva-crm/`, `build/`, `releases/`, `*.apk`, `*.exe`, or `*.zip`.

3. **Android In-Place Upgrade Continuity**
   - Never change `applicationId` (`com.crmtool.app`), signing certificate, or Android Drift SQLite path (`getApplicationDocumentsDirectory()/crm_tool_offline.sqlite`).
   - Strictly increment `versionCode` in `android/app/build.gradle.kts` (and matching build number in `pubspec.yaml`, `app_config.dart`, `Runner.rc`) on every release.
   - Always preserve top-level `"latestVersion"` and `"apkUrl"` in `version.json` and release asset name `"app-release.apk"` for backward compatibility with older phones.

4. **Windows Desktop Safety Guards**
   - Guard Android-only calls (`flutter_displaymode`, `local_auth`, Android notification permission prompts) behind `!kIsWeb && Platform.isAndroid`.
   - Preserve `SafeSecureKVStore` → `EncryptedFileKVStore` fallback so Windows Credential Manager errors never crash startup or App Lock.
   - Store Windows SQLite DB and `window_state.json` under `getApplicationSupportDirectory()` (`%APPDATA%`) so upgrades/uninstalls never wipe customer data.
   - Keep the Win32 mutex name `Local\CRM_TOOL_SINGLE_INSTANCE_V1_COM_CRMTOOL_APP` matched in both `windows/runner/main.cpp` and `installer/crm_tool.iss`.

5. **Zero-404 Release Order**
   1. Bump version numbers across `pubspec.yaml`, `app_config.dart`, `build.gradle.kts`, and `Runner.rc`.
   2. Run `scripts/build-update.ps1 -Version <VER> -EnvPath "C:\harva-crm\.env"`.
   3. Push source changes to `main` (leave `version.json` untouched).
   4. Publish GitHub Release (`v<VER>-stable`) attaching `app-release.apk`, `CRM-TOOL-Setup-v<VER>.exe`, and `CRM-TOOL-Windows-v<VER>-portable.zip`.
   5. Verify **HTTP 200** + exact `Content-Length` on all `/releases/latest/download/...` URLs.
   6. Only then update, commit, and push `version.json` with verified SHA-256 hashes.

---

## 4. Current Baseline Snapshot

- **Latest Release:** `v1.1.0` (`versionCode 2`, tag `v1.1.0-stable`)
- **Automated Tests:** `18` passing tests across `test/domain_test.dart`, `test/services_test.dart`, and `test/widget_test.dart`
- **Drift Schema Version:** `1` (additive-only `onUpgrade` policy)
- **GitHub Repository Slug:** `chetannn77/crm-tool-flutter-android` (do not rename)

### Verification Commands
```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze lib test
flutter test -r expanded
```
