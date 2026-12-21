# Changelog

All notable changes to **CRM TOOL** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [1.1.0] - 2026-12-21

### Added
- **Supabase Realtime & Focus Sync:** Debounced `postgres_changes` subscriptions on `clients`, `deals`, `deal_activities`, and `deal_payments` (`RealtimeDebouncer` + `SupabaseRealtimeBridge`), automatic sync on Android resume and Windows focus regain, and trailing resync queuing so concurrent writes are never lost.
- **Dual-Platform In-App Updater:** Streaming download progress dialog, optional SHA-256 checksum verification with tamper rejection, native Android `FileProvider` APK installer (`REQUEST_INSTALL_PACKAGES` + OS permission prompt + browser fallback), and Windows Setup EXE detached launch with graceful exit.
- **Native Windows Desktop App (`CRM TOOL.exe`):**
  - Win32 single-instance mutex locking with restore-on-relaunch message.
  - Window bounds/maximized state persistence (`1100×700` minimum) via `window_manager`.
  - System tray icon, menu (`Open CRM TOOL`, `Sync Now`, `Minimize to Tray on Close`, `Quit`), and live due/overdue tooltip via `tray_manager`.
  - Native Windows toast reminders for 3x daily & exact-time follow-ups with graceful in-app banner fallback.
  - Responsive collapsible desktop sidebar (`>= 900px`) and multi-column grids (`>= 1000px`).
  - Keyboard shortcuts (`Ctrl+K`/`Ctrl+F` Search, `Ctrl+N` Quick Inquiry, `Ctrl+R`/`F5` Sync, `Ctrl+1..5` Tabs, `Esc` Close).
  - Native Windows Save As dialog for A4 Bank-Statement PDF, receipt PDF, CSV, and JSON backups with **Open PDF File** / **Open Folder** actions.
  - Clipboard fallback when no `tel:` dialer app is configured.
  - Multi-resolution Windows icon (`assets/app_icon.ico` & `windows/runner/resources/app_icon.ico`) and `Runner.rc` product metadata.
- **Resilient Windows Secure Storage:** `SafeSecureKVStore` with HMAC-SHA256 authenticated `EncryptedFileKVStore` fallback if OS credential storage throws an error.
- **Inno Setup 6 Installer & Unified Build Script:** `installer/crm_tool.iss` and upgraded `scripts/build-update.ps1` producing APK, portable ZIP, and Setup EXE with SHA-256 checksums.
- **Expanded Tests:** Added unit and widget tests for `RealtimeDebouncer`, legacy & dual-platform `version.json` parsing, SHA-256 verification/rejection, Drift v1.0.0 data preservation, `EncryptedFileKVStore` fallback/tamper detection, `WindowPrefs` clamping, and 1280px desktop sidebar layout.

### Changed
- Android `versionCode` incremented from `1` to `2` (`versionName` `1.1.0`) while keeping `applicationId` (`com.crmtool.app`), signing certificate, and Drift SQLite path unchanged for in-place upgrades.
- Windows Drift SQLite database placed under `getApplicationSupportDirectory()` (`%APPDATA%`) so upgrades and uninstalls preserve customer data.
- `version.json` extended additively with `apkSha256`, `windowsVersion`, `windowsUrl`, `windowsPortableUrl`, `windowsSha256`, and nested `windows` object while preserving legacy `latestVersion` and `apkUrl` keys for `v1.0.0` installs.

## [1.0.0] - 2026-12-19

### Added
- Initial Android release synced with shared Supabase workspace (`HarvaSupabaseSyncGateway`, `HarvaSchemaAdapter`, `RemoteBackendKind.harvaShared`).
- Offline-first Drift SQLite database with FIFO `sync_outbox` queue.
- Locked 6-stage follow-up pipeline with 3x daily reminders, exact-time alerts, and auto-clear on Done/Rescheduled/Closed.
- Payment ledger (UPI, Bank Transfer, Cash), A4 Bank-Statement PDF export, CSV export, JSON backup/restore, and 30-day Trash Bin.
- Salted SHA-256 App Lock PIN with biometric unlock on Android.
- Backward-compatible `version.json` update check pointing to GitHub Releases `app-release.apk`.
