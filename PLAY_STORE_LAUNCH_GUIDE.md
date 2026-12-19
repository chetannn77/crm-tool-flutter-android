# CRM TOOL Android — Google Play Store Launch Guide

This guide walks through deploying the multi-tenant backend, signing the release `.aab`, answering Play Console Data Safety & App Content declarations, and shipping production updates.

---

## 1. Backend Setup (Public Multi-Tenant SaaS)
1. Create a Supabase project (or reuse an empty multi-tenant project).
2. Open the Supabase **SQL Editor** and run [`supabase/schema.sql`](supabase/schema.sql) once (idempotent).
   - Enables Row Level Security (`RLS`) across `workspaces`, `workspace_members`, `clients`, `deals`, `deal_activities`, `deal_payments`, and `user_preferences`.
   - Installs `bootstrap_workspace(p_company_name)` RPC, auto-signup trigger (`handle_new_user`), and self-serve account deletion RPC (`delete_my_account`).
3. Configure **Authentication → URL Configuration**:
   - Enable Email + Password provider.
   - Add deep-link/site URL for password reset flows.

---

## 2. Create Your Upload Keystore (First Release Only)
Run once on your machine (back up the `.jks` file in a password manager + hardware vault — **losing it blocks future updates**):

```powershell
keytool -genkey -v -keystore android\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Copy [`android/key.properties.example`](android/key.properties.example) to `android/key.properties` and fill in your real passwords. Both `android/key.properties` and `*.jks` are excluded from git in `.gitignore`.

---

## 3. Build Release App Bundle (`.aab`) with R8 + Obfuscation
Pass public Supabase credentials (`SUPABASE_URL` & `SUPABASE_ANON_KEY`) via `--dart-define` (never embed `service_role` keys):

```powershell
flutter build appbundle --release `
  --obfuscate --split-debug-info=build/app/outputs/symbols `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY `
  --dart-define=UPDATE_MANIFEST_URL=https://your-domain.com/version.json `
  --dart-define=PRIVACY_POLICY_URL=https://your-domain.com/privacy
```

Outputs:
- Play Store bundle: `build/app/outputs/bundle/release/app-release.aab`
- Native symbolication / crash de-obfuscation symbols (archive per release): `build/app/outputs/symbols/`
- Mapping file from R8 shrinking: `build/app/outputs/mapping/release/mapping.txt`

For direct APK sideload testing:
```powershell
flutter build apk --debug
```

---

## 4. Play Console App Content & Data Safety Answers
- **Target API & Package ID:** `com.crmtool.app`, `minSdk 24`, `targetSdk 35`, `android:allowBackup="false"`.
- **Account Deletion (Mandatory):** Built into **Settings → Delete Account & Wipe Data** (wipes local SQLite/Keystore secrets and invokes `delete_my_account()` in Supabase). Provide your hosted Privacy Policy deletion instructions URL matching `PRIVACY_POLICY_URL`.
- **Permissions Used:**
  - `INTERNET` — Cloud sync & update manifest check
  - `POST_NOTIFICATIONS` / `RECEIVE_BOOT_COMPLETED` / `VIBRATE` — 3x daily follow-up digests and deal reminder alerts (uses non-restricted `inexactAllowWhileIdle`, no `USE_EXACT_ALARM`)
  - `USE_BIOMETRIC` — Optional fingerprint/face App Lock unlock
- **Data Safety Disclosure:**
  - **Collected & Stored securely in workspace:** Name/Email (Account management & auth), User-entered client contacts/deals/payment records (App functionality, encrypted in transit over HTTPS/TLS and at rest on Supabase + Android Keystore for PIN/tokens).
  - **Data Shared with Third Parties:** No (business data is tenant-isolated via RLS and never sold or used for ads).
  - **Security Practices:** Data encrypted in transit, user can export JSON/CSV backups and request immediate permanent account deletion in-app.

---

## 5. Privacy Policy Template Summary
Publish a public HTTPS page at `PRIVACY_POLICY_URL` covering:
1. Controller/contact email and app name (`CRM TOOL`).
2. Purpose of processing: client inquiry follow-up tracking, deal management, payment ledger tracking, and PDF statement generation initiated by the business owner.
3. On-device storage (SQLite + Android Keystore for App Lock PIN/tokens) and optional Supabase tenant-isolated cloud sync.
4. No third-party ad SDKs or analytics trackers.
5. Account deletion & data export rights directly inside **Settings**.
