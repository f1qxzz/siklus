# Siklus MVP Task List

## Snapshot Implementasi (10 November 2026)

- Implemented: encrypted Drift storage/key rotation, validation and prediction domain, onboarding, quick/full log, calendar/date detail, statistics, local reminders, encrypted backup/import, persisted theme, and delete-all flow.
- Verified on this Windows host: `flutter analyze` clean; all 41 current unit/widget tests pass; handwritten Dart line coverage is 83.31% with generated Drift `*.g.dart` excluded (61.26% including generated files); Android debug and release APK builds succeed.
- Still open: fertile-window estimate; database migration harness; Riverpod-driven cross-feature state; accessibility and large-text checks; Android/iOS device and notification checks; offline/network audit; release/privacy/medical approvals and usability gates.
- iOS build/device verification requires macOS and Xcode. The Android release APK is locally debug-signed and is not a store artifact.

## Documentation Gate

- [x] PRD MVP dan scope P0/P1/P2
- [x] Feature flow blueprint dan state model
- [x] UI/UX spec dan page review checklist
- [x] Data dictionary dan invariant
- [x] Content/medical safety contract
- [x] Privacy threat model
- [x] Test matrix
- [x] ADR arsitektur local-first
- [x] Release checklist dan documentation map
- [x] Master Build Specification sebagai canonical source of truth
- [x] Product defaults locked: prediction baseline, import conflicts, encryption candidate, P1 app lock
- [ ] Approval gates: encryption spike, medical reviewer, privacy/legal review

## Phase 0 — Contract dan Bootstrap

- [ ] Task 1: Scaffold Flutter project dan CI baseline
- [ ] Task 2: Domain types, validation, dan localization contract

### Checkpoint A

- [ ] Analyze clean
- [ ] Unit test green
- [ ] Dependency allowlist disetujui
- [ ] Network SDK/permission audit awal selesai

## Phase 1 — Privacy Foundation

- [ ] Task 3: Database key lifecycle dan encrypted database opener
- [ ] Task 4: Drift schema, repositories, dan migration harness
- [ ] Task 5: Privacy center dan destructive data lifecycle
- [ ] Task 5b: Minor/privacy consent dan medical safety content contract

### Checkpoint B

- [ ] DB encrypted dan unreadable tanpa key
- [ ] Migration/rollback tests green
- [ ] Delete all teruji
- [ ] Network inspector 0 request
- [ ] Medical/privacy content contract direview

## Phase 2 — Core User Journey

- [ ] Task 6: Onboarding flow
- [ ] Task 7: Quick log dan daily log lengkap
- [ ] Task 8: Prediction engine dan confidence
- [ ] Task 9: Today dashboard dan insight statis

### Checkpoint C

- [ ] First run → onboarding → Today offline
- [ ] Quick log ≤3 tap dan ≤10 detik
- [ ] Prediction fixtures lulus
- [ ] Empty/error/low-confidence states tersedia

## Phase 3 — Calendar, Reminders, Backup

- [ ] Task 10: Calendar dan detail tanggal
- [ ] Task 11: Local notification scheduler
- [ ] Task 12: JSON export/import dan round-trip

### Checkpoint D

- [ ] Calendar E2E bekerja
- [ ] Notification device test lulus
- [ ] Export → delete → import green
- [ ] Temporary sensitive files dibersihkan
- [ ] Encrypted export passphrase flow teruji

## Phase 4 — Statistics, Settings, Hardening

- [ ] Task 13: Statistics dan trends
- [ ] Task 14: Settings, theme, accessibility, dan app lock
- [ ] Task 15: Security/privacy release gate
- [ ] UX polish: privacy visibility, confidence explanation, undo feedback, progressive disclosure, dan reduced-motion states

### Checkpoint E

- [ ] Analyze/test/coverage lulus
- [ ] Critical E2E green
- [ ] Cold start <2 detik
- [ ] Security/privacy gate lulus
- [ ] Store privacy/data-safety declaration konsisten
- [ ] Medical reviewer sign-off selesai
- [ ] Usability test minimal 5 pengguna selesai
- [ ] UX interaction checklist lulus pada onboarding, quick log, kalender, prediksi, dan destructive actions
- [ ] Implementation sync contract lulus: setiap fitur punya domain source, UI state, dan verification test

## Urutan Eksekusi Full Build dan Test

Ikuti urutan ini; tiap fitur dianggap selesai sesudah test tahapnya hijau. Checklist lama di atas tetap jadi checkpoint/gate.

1. **Baseline dan kontrak** — kunci scope P0, app identity, struktur feature-first, dependency/permission audit, `flutter analyze`, test awal, Android build, dan catat keterbatasan iOS.
2. **Domain/data contract** — types/enums, 24 symptom codes, validasi, LocalDate timezone-safe, dan prediction deterministik (maksimal 6 siklus). Test: batas input, fixtures 0/1/2/3+/6 siklus, variasi tinggi, data invalid/incomplete.
3. **Privacy foundation** — random DB key di secure storage, Drift + SQLite3MultipleCiphers, fail-closed cipher check, schema/constraints/migrations, repositories/use cases, transactions. Test: key lifecycle, reopen/wrong key/plaintext scan, CRUD, unique dates, migration/rollback, transaction rollback; device Android+iOS.
4. **Onboarding** — welcome/privacy, tahun lahir opsional, pola siklus, haid terakhir/skip, review/disclaimer, back/skip tanpa auto-advance, submit atomik. Test: validasi, navigasi, rollback, restart persistence, semantics.
5. **Logging** — quick log maksimal 3 tap dengan autosave/snackbar/undo; full log dengan flow, 24 gejala di data dictionary, mood, energy, sleep 0..24 step 0.5, notes maks 1000, edit/backfill. Test: domain/repository/widget, undo, duplicate date, backfill confirmation, restart.
6. **Ringkasan/prediksi** — Riverpod state dari database, fase/rentang/confidence/alasan/disclaimer, quick log, curated local insight, privacy badge. Test: loading/empty/error/normal/low-confidence dan prediksi refresh sesudah save/undo.
7. **Kalender** — month navigation, phase strip, actual/prediction/fertile estimate, date detail, edit/catat tanggal; marker dibedakan pakai label/icon/pattern selain warna. Test: month/leap boundaries, markers, detail, semantics, dark mode.
8. **Statistik** — 3/6/12 cycles, averages/variation/period length/recorded patterns, empty/insufficient-data. Test: calculation fixtures, ranges, chart labels dan semantics.
9. **Reminder lokal** — izin, generic notification, waktu lokal, toggle, reschedule/cancel, deep link; tanpa push. Test: scheduler/timezone/DST/denied permission dan device Android+iOS.
10. **Encrypted backup/restore** — passphrase-encrypted JSON, schema/size validation, preview, replace/merge, duplicate skip, conflict keep-local/report, transaction, cleanup temp files. Test: round-trip export-delete-import, wrong passphrase/corrupt/schema invalid, conflict/rollback/no residual plaintext.
11. **Privacy Center/delete all** — data controls, export, safe confirmation; delete reminders, DB/key/temp files dan balik first-run. Test: key invalidation, restart clean state, reminder cancellation, partial failure recovery, plaintext scan.
12. **Settings/accessibility/hardening** — system/light/dark, font 200%, screen reader, touch targets, reduced motion, seluruh error/recovery states. App lock tetap P1 kecuali dikerjakan dan diverifikasi terpisah. Test widget semantics, text scale, reduced motion, analyzer.
13. **E2E + release** — flow first-run → onboarding → summary → quick/full log → calendar → stats → encrypted backup/restore → delete all. Jalankan unit/widget/integration/E2E, coverage critical code >=80%, analyze, Android debug/release build, offline/network & dependency/permission/manifest/log/plaintext audit, device lifecycle/notification/font checks.
14. **External release gates** — medical reviewer sign-off, privacy/legal review, policy/disclaimer/store declarations, icon/trademark review, minimal 5-user usability test, cold-start target, dan bukti iOS. Tandai release-ready hanya kalau semua gate ini ditutup.
