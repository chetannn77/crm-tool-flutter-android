# CRM TOOL

**Unified Offline-First CRM for Android & Windows**

Focused 6-stage client follow-ups, live Supabase Realtime sync, payment ledger tracking, A4 bank-statement PDF export, and SHA-256 verified in-place updates — built with Flutter, Dart, Drift SQLite, and Supabase.

![Version](https://img.shields.io/badge/version-v1.1.0-2563EB?style=flat-square)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20Windows-0F172A?style=flat-square)
![Stack](https://img.shields.io/badge/stack-Flutter%20%7C%20Dart%20%7C%20Drift%20%7C%20Supabase-047857?style=flat-square)
[![CI](https://github.com/chetannn77/crm-tool-flutter-android/actions/workflows/ci.yml/badge.svg)](https://github.com/chetannn77/crm-tool-flutter-android/actions/workflows/ci.yml)

---

## Downloads (Latest Release: v1.1.0)

| Platform | Package | Download | Notes |
| --- | --- | --- | --- |
| **Android** (API 24+) | `app-release.apk` | [Download APK](https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/app-release.apk) | Updates in-place over `v1.0.0` without losing data |
| **Windows x64** (Installer) | `CRM-TOOL-Setup-v1.1.0.exe` | [Download Setup EXE](https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/CRM-TOOL-Setup-v1.1.0.exe) | Desktop & Start Menu shortcuts; preserves `%APPDATA%` DB on upgrade |
| **Windows x64** (Portable) | `CRM-TOOL-Windows-v1.1.0-portable.zip` | [Download Portable ZIP](https://github.com/chetannn77/crm-tool-flutter-android/releases/latest/download/CRM-TOOL-Windows-v1.1.0-portable.zip) | Extract and run `CRM TOOL.exe` directly |
| **Release Notes** | `v1.1.0-stable` | [View Release Notes](https://github.com/chetannn77/crm-tool-flutter-android/releases/tag/v1.1.0-stable) | Checksums, changelog, and upgrade notes |

> **Target platforms:** Android (`.apk`) and Windows x64 (`.exe`) only. There is no Web target.

---

## Features

### Core (Shared Across Android & Windows)
- **Offline-first Drift SQLite** with FIFO `sync_outbox` queue — works reliably offline and syncs automatically when reconnected.
- **Supabase Realtime + Focus Sync** — debounced live subscriptions on `clients`, `deals`, `deal_activities`, and `deal_payments` with pre-sync JWT refresh and graceful handling of missing/restricted optional tables or columns.
- **Locked 6-Stage Pipeline** — `New Inquiry` → `Site Visited / RFQ` → `Quotation Sent` → `Confirmed / Working` → `Completed` (blocked until balance settles) or `Lost` (with structured loss reason).
- **3x Daily & Exact-Time Follow-Up Reminders** — Morning / Afternoon / Evening digests plus exact-time triggers that auto-clear when marked Done, rescheduled, or closed.
- **Payment Ledger & A4 Bank-Statement PDF** — UPI, Bank Transfer, and Cash tracking with period Opening / Billed / Received / Closing summaries, PDF receipts, CSV export (formula-injection safe), and full JSON backup/restore.
- **PIN App Lock** — salted SHA-256 PIN verification with 5-attempt lockout cooldown and configurable auto-lock timeout.
- **In-App Updater** — checks `version.json`, verifies SHA-256 checksums, and upgrades in-place without wiping local SQLite data.

### Android
- **High refresh rate display** (`flutter_displaymode`) and crisp mobile bottom navigation layout.
- **Biometric unlock** (Fingerprint / Face via `local_auth`) paired with Android Keystore secure storage.
- **Scheduled OS notifications** (`flutter_local_notifications` + boot receiver) and direct `tel:` / WhatsApp (`wa.me`) quick actions.
- **Native APK Installer** via `FileProvider` + `REQUEST_INSTALL_PACKAGES` with in-app download progress and browser fallback.
- **In-place upgrade continuity** — same `applicationId` (`com.crmtool.app`), signing certificate, and SQLite path across releases.

### Windows Desktop
- **Single-Instance Lock** (Win32 named mutex) prevents duplicate processes and restores/focuses the existing window (including from tray).
- **Window & System Tray Management** (`window_manager` + `tray_manager`) — minimum `1100×700`, remembers last size/position/maximized state, minimize-to-tray toggle, live overdue/due tooltip, and clean shutdown.
- **Desktop Toast Reminders** — 3x daily and exact-time notifications with graceful in-app banner fallback.
- **Responsive Desktop UI** — collapsible sidebar navigation (`>= 900px`) and multi-column grids on Today, Pipeline, Payments, Reports, and Settings (`>= 1000px`).
- **Keyboard Shortcuts**:
  - `Ctrl+K` / `Ctrl+F` — Focus search
  - `Ctrl+N` — New Quick Inquiry
  - `Ctrl+R` / `F5` — Sync now
  - `Ctrl+1`..`5` — Switch Today / Pipeline / Payments / Reports / Settings
  - `Esc` — Close open dialog or sheet
- **Native File & Contact Workflows** — Save As dialog for PDF, CSV, and JSON backups with **Open PDF File** / **Open Folder** actions; clipboard fallback if no `tel:` dialer is configured.
- **Resilient Secure Storage** — automatic HMAC-SHA256 authenticated encrypted file fallback (`EncryptedFileKVStore`) if Windows Credential Manager returns an error.

---

## Screenshots

<!-- Optional: add screenshots under docs/screenshots/ and reference them here. -->
_Screenshots coming soon (optional)._

---

## Repository Structure

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/        # Bug report & feature request templates
│   └── workflows/ci.yml       # Format, analyze & test CI pipeline (no secrets)
├── android/                   # Android Gradle project, FileProvider & Kotlin installer bridge
├── assets/                    # Multi-resolution app_icon.ico bundled for Windows tray
├── installer/                 # Inno Setup 6 script (crm_tool.iss)
├── lib/
│   ├── core/                  # AppConfig (dart-define) & Material 3 monochrome/cobalt theme
│   ├── data/                  # Drift AppDatabase, CrmRepository & SyncEngine + Realtime bridge
│   ├── domain/                # Pure models, DealStage, ReminderEngine, StatementCalculator & utils
│   ├── services/              # AppLock, SecureKVStore, Notifications, PDF, Backup, Update, DesktopShell
│   ├── state/                 # CrmController (ChangeNotifier state & lifecycle orchestration)
│   └── ui/                    # Mobile + responsive desktop screens, sheets & shared widgets
├── scripts/
│   └── build-update.ps1       # Unified Android APK + Windows EXE/ZIP/Setup build script
├── supabase/                  # Reference schema & additive migration SQL scripts
├── test/                      # Unit, integration & responsive widget tests (18 tests)
├── windows/                   # Win32 runner (single-instance mutex, Runner.rc, CMakeLists)
├── .env.example               # Empty runtime config template (copy to local .env outside Git)
├── AGENTS.md                  # Technical handoff guide for developers & AI agents
├── CHANGELOG.md               # Release history (Keep a Changelog)
├── CONTRIBUTING.md            # Formatting, testing & PR checklist
├── UPDATE_WORKFLOW.md         # Zero-404 dual-platform release guide
└── version.json               # Live backward-compatible update manifest
```

---

## Quick Start

### Prerequisites
- **Flutter SDK** `3.44+` (Dart `3.12+`)
- **Android builds:** JDK 17 + Android SDK (`compileSdk 37`, `minSdk 24`, `targetSdk 35`)
- **Windows builds:** Visual Studio 2022 Build Tools with **Desktop development with C++** and **C++ ATL** (`Microsoft.VisualStudio.Component.VC.ATL`)
- **Windows Setup installer (optional):** Inno Setup 6 (`ISCC.exe`)

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Runtime Environment (Optional for Cloud Sync)
Copy [`.env.example`](.env.example) to a local file **outside Git** (never commit `.env`), or omit keys to launch directly in **Local Offline Workspace** mode:

```ini
SUPABASE_URL=
SUPABASE_ANON_KEY=
UPDATE_MANIFEST_URL=https://raw.githubusercontent.com/chetannn77/crm-tool-flutter-android/main/version.json
```

### 3. Run Locally
```bash
# Android device or emulator
flutter run --dart-define-from-file=.env

# Windows desktop
flutter run -d windows --dart-define-from-file=.env
```

### 4. Build Release Artifacts (Android + Windows)
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-update.ps1 -Version 1.1.0 -EnvPath "C:\harva-crm\.env"
```

### 5. Verify Locally
```bash
dart format --output=none --set-exit-if-changed lib test
dart analyze lib test
flutter test -r expanded
```

---

## Documentation

| Document | Purpose |
| --- | --- |
| [`AGENTS.md`](AGENTS.md) | Architecture map, non-negotiables & handoff guide for developers and AI agents |
| [`UPDATE_WORKFLOW.md`](UPDATE_WORKFLOW.md) | Zero-404 release steps for publishing APK + Windows installers and `version.json` |
| [`CHANGELOG.md`](CHANGELOG.md) | Version-by-version release notes |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Branching, formatting, tests & PR checklist |
| [`PLAY_STORE_LAUNCH_GUIDE.md`](PLAY_STORE_LAUNCH_GUIDE.md) | Optional Play Store publishing reference |

---

## Security

- Live Supabase URLs, publishable/anon keys, and signing credentials are **never** committed to Git. They are injected exclusively at build/run time via `--dart-define` from a local `.env` file kept outside the repository.
- Release binaries (`releases/`, `*.apk`, `*.aab`, `*.exe`, `*.zip`) and keystores (`*.jks`, `*.keystore`, `android/key.properties`) are strictly gitignored.
- Update downloads use HTTPS only and verify SHA-256 checksums before invoking the OS installer.

---

## License & Ownership

Copyright © 2026 **CRM TOOL** (`chetannn77`). No open-source license file is currently attached to this repository; source code is proprietary and all rights are reserved by the repository owner.
