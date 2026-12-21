# Contributing to CRM TOOL

Thank you for helping keep **CRM TOOL** clean, reliable, and safe across Android and Windows.

---

## Scope

- Supported targets are **Android (`.apk`)** and **Windows x64 (`.exe`)** only.
- Read [`AGENTS.md`](AGENTS.md) before modifying sync, local DB, signing, or release scripts.

---

## Branching & Commits

- Branch from `main` using descriptive names (e.g., `feat/windows-shortcuts`, `fix/sync-retry`).
- Use [Conventional Commits](https://www.conventionalcommits.org/):
  - `feat:` — new user-facing feature
  - `fix:` — bug fix
  - `docs:` — documentation only
  - `refactor:` — code restructuring without behavior change
  - `chore:` — tooling, CI, or formatting

---

## Local Verification (Required Before PR)

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze lib test
flutter test -r expanded
```

---

## Security & Release Rules

- **Never commit** `.env`, `*.jks`, `*.keystore`, `android/key.properties`, `harva-crm/`, `build/`, `releases/`, `*.apk`, `*.exe`, or `*.zip`.
- **Never hardcode** Supabase URLs, project IDs, anon/service keys, or tokens in code, tests, docs, or CI files.
- Do not change Android `applicationId` (`com.crmtool.app`), signing configuration, or the Android Drift database path (`crm_tool_offline.sqlite`).
- For database changes, add only non-destructive, additive `MigrationStrategy.onUpgrade` steps and include a preservation test.

---

## Pull Request Checklist

- [ ] Scope matches Android and/or Windows (no Web-only workarounds)
- [ ] `dart format --output=none --set-exit-if-changed lib test` passes
- [ ] `dart analyze lib test` reports **0** issues
- [ ] `flutter test -r expanded` passes (new tests added for new logic)
- [ ] No secrets, credentials, keystores, or build artifacts staged
- [ ] `CHANGELOG.md` / docs updated if user-facing behavior changed
