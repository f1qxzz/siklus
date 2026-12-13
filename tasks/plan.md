# Implementation Plan: Siklus MVP

## Overview

Membangun aplikasi period tracker offline-first untuk Android dan iOS dengan Flutter. Implementasi dipotong secara vertikal: setiap fase menghasilkan bagian aplikasi yang dapat dijalankan dan diuji. Privacy dan enkripsi dikerjakan paling awal karena menjadi fondasi produk, bukan fitur tambahan.

## Architecture Decisions

- **Flutter + Dart:** satu codebase Android/iOS, cocok untuk UI konsisten dan aplikasi offline.
- **Feature-first structure:** fitur dikelompokkan berdasarkan domain agar mudah dirawat.
- **Riverpod:** state yang eksplisit, testable, dan cocok untuk immutable state.
- **GoRouter:** routing deklaratif untuk onboarding, app shell, lock screen, dan deep link notifikasi.
- **Drift + SQLite:** typed queries dan migration test.
- **SQLCipher:** database encrypted at-rest.
- **flutter_secure_storage:** key database di Android Keystore/iOS Keychain.
- **flutter_local_notifications:** scheduling lokal tanpa push/backend.
- **No network dependency:** dependency allowlist tidak boleh membawa analytics, crash SDK, ads, remote config, atau HTTP client untuk runtime MVP.
- **Repository boundary:** UI bergantung pada use case/repository, bukan langsung ke database.

## Target Project Structure

```text
lib/
  app/
    app.dart
    router.dart
    theme/
  core/
    crypto/
    database/
    errors/
    localization/
    permissions/
    time/
  features/
    onboarding/
    today/
    logging/
    calendar/
    prediction/
    insights/
    statistics/
    notifications/
    backup/
    privacy/
    settings/
  shared/
    widgets/
    models/
test/
  unit/
  widget/
  integration/
integration_test/
docs/
tasks/
```

## Dependency Allowlist Awal

Versi final dikunci setelah compatibility check Flutter SDK.

- `flutter_riverpod`
- `go_router`
- `drift`
- `sqlite3_flutter_libs`
- SQLCipher-compatible Drift/SQLite implementation yang diverifikasi
- `flutter_secure_storage`
- `flutter_local_notifications`
- `intl`
- `file_picker`
- `share_plus` untuk share sheet export
- `path_provider`
- `freezed`/`json_serializable` hanya bila benar-benar dibutuhkan

Encrypted export wajib MVP. Gunakan KDF modern dan authenticated encryption dari package yang diaudit; jangan mengimplementasikan algoritma kriptografi sendiri. Setiap dependency harus punya alasan, lisensi yang sesuai, dan hasil audit transitif. `http`, Firebase, Sentry, Crashlytics, analytics, ads, attribution, remote config, dan package tracking dilarang untuk runtime MVP.

## Dependency Graph

```text
Project bootstrap
  -> encrypted storage + key lifecycle
  -> database schema + migrations
  -> domain models + validation
  -> prediction engine + confidence
  -> repositories/use cases
  -> onboarding + quick log
  -> calendar + today dashboard
  -> notifications
  -> backup/import/delete
  -> statistics + insights
  -> lock/accessibility/polish
  -> privacy/security release gates
```

## Task List

### Phase 0 — Contract dan Bootstrap

#### Task 1: Scaffold Flutter project dan CI baseline

**Acceptance criteria**

- [ ] Flutter project Android/iOS dapat build dalam mode debug.
- [ ] Lint, formatting, test command, dan coverage command tersedia.
- [ ] Tidak ada dependency/network SDK di luar allowlist.
- [ ] Struktur feature-first dibuat tanpa business logic dummy.

**Verification**

- `flutter analyze`
- `flutter test`
- `flutter build apk --debug`
- dependency tree dan Android manifest direview.

**Dependencies:** None  
**Scope:** Medium

#### Task 2: Definisikan domain types, validation, dan localization contract

**Acceptance criteria**

- [ ] Enum flow, mood, energy, symptom, confidence, dan source typed.
- [ ] Validator menolak tanggal/range invalid tanpa crash.
- [ ] Semua user-facing string MVP punya key Bahasa Indonesia.
- [ ] Tidak ada string medis/prediksi yang tersebar di widget.

**Verification**

- Unit test boundary values dan invalid input.
- Golden/list review untuk copy disclaimer.

**Dependencies:** Task 1  
**Scope:** Small

### Checkpoint A — Bootstrap

- [ ] Analyze clean.
- [ ] Unit test green.
- [ ] Dependency allowlist disetujui.
- [ ] Tidak ada network SDK/permission yang belum dijelaskan.

### Phase 1 — Privacy Foundation

#### Task 3: Database key lifecycle dan encrypted database opener

**Acceptance criteria**

- [ ] Key dibuat memakai secure random saat first run.
- [ ] Key hanya tersimpan di Keystore/Keychain.
- [ ] Database dapat dibuka ulang dengan key yang sama.
- [ ] Database tidak terbaca sebagai plaintext tanpa key.
- [ ] Key/data deletion path teruji.

**Verification**

- Integration test open/close/reopen.
- File inspection test tanpa key.
- Test delete database + key.

**Dependencies:** Task 1  
**Scope:** Large

#### Task 4: Drift schema, repositories, dan migration harness

**Acceptance criteria**

- [ ] Profile, Cycle, FlowEntry, DailyLog, Settings tersedia.
- [ ] Foreign key, unique date, enum/range constraint aktif.
- [ ] Repository tidak mengekspos raw database ke UI.
- [ ] Migration test tersedia untuk setiap schema version.

**Verification**

- Repository integration tests.
- Migration up/down compatibility test sesuai strategi.
- Transaction rollback test.

**Dependencies:** Task 2, Task 3  
**Scope:** Large

#### Task 5: Privacy center dan destructive data lifecycle

**Acceptance criteria**

- [ ] Privacy center menjelaskan local-only, key, export, dan delete.
- [ ] Delete all meminta konfirmasi eksplisit dan menghapus seluruh entitas.
- [ ] Error delete tidak meninggalkan state setengah terhapus tanpa feedback.
- [ ] Tidak ada data sensitif pada logs.

**Verification**

- Integration test delete/reopen.
- Log redaction test.
- Manual app-switcher/lock screen check.

**Dependencies:** Task 3, Task 4  
**Scope:** Medium

#### Task 5b: Minor/privacy consent dan medical safety content contract

**Acceptance criteria**

- [ ] Data minimization untuk target usia 15+ terdokumentasi.
- [ ] Copy consent/privacy untuk pengguna minor direview sesuai target store dan yurisdiksi rilis.
- [ ] Red-flag guidance, emergency copy, dan forbidden medical claims memiliki content contract.
- [ ] Insight/prediction copy memiliki owner dan medical reviewer.

**Verification**

- Legal/privacy checklist signed off.
- Content lint untuk istilah terlarang.
- Review tertulis dari medical reviewer sebelum content bundle dikunci.

**Dependencies:** Task 2, Task 5  
**Scope:** Medium

### Checkpoint B — Privacy Foundation

- [ ] DB encrypted dan tidak readable tanpa key.
- [ ] Migration dan rollback tests green.
- [ ] Delete all sudah diuji.
- [ ] Network inspector tetap 0 request.

### Phase 2 — Core User Journey

#### Task 6: Onboarding flow

**Acceptance criteria**

- [ ] Tahun lahir opsional, cycle length, period length, last period date tervalidasi.
- [ ] User dapat skip last date dengan state yang eksplisit.
- [ ] Disclaimer wajib dibaca/ditampilkan sebelum selesai.
- [ ] Onboarding state tersimpan lokal dan tidak berulang setelah selesai.

**Verification**

- Widget tests setiap step.
- Integration test first-run sampai Today.
- Usability timing target <2 menit.

**Dependencies:** Task 4, Task 2  
**Scope:** Medium

#### Task 7: Quick log dan daily log lengkap

**Acceptance criteria**

- [ ] Quick flow haid mulai/masih berlangsung selesai ≤3 tap.
- [ ] Full log mendukung flow, 20–25 gejala, mood, energi, tidur, notes.
- [ ] Autosave atomic; edit tanggal dan backfill tersedia.
- [ ] Input notes dibatasi dan divalidasi.

**Verification**

- Unit tests validation.
- Widget tests tap path dan autosave state.
- E2E/device test target ≤10 detik.

**Dependencies:** Task 4, Task 6  
**Scope:** Large

#### Task 8: Prediction engine dan confidence

**Acceptance criteria**

- [ ] Tidak ada prediksi sebelum data minimum terpenuhi.
- [ ] Weighted average maksimal 6 siklus terakhir.
- [ ] Variasi/outlier memengaruhi range dan confidence.
- [ ] Disclaimer muncul pada output prediksi dan fertile estimate.
- [ ] Engine deterministic, pure, dan tidak bergantung widget/timezone UI.

**Verification**

- Unit tests synthetic regular cycle dengan error ≤±2 hari.
- Unit tests irregular/outlier/missing cycle.
- Snapshot test output confidence dan explanation.

**Dependencies:** Task 2, Task 4  
**Scope:** Large

#### Task 9: Today dashboard dan insight statis

**Acceptance criteria**

- [ ] Dashboard menjawab posisi siklus, prediksi, confidence, dan aksi log.
- [ ] Insight berasal dari content bundle lokal dan versioned.
- [ ] Tidak ada diagnosis/overclaim.
- [ ] Empty, low-confidence, dan missing-data states tersedia.

**Verification**

- Widget tests semua state.
- Content lint untuk disclaimer/forbidden claims.
- Screen reader semantic test.

**Dependencies:** Task 7, Task 8  
**Scope:** Medium

### Checkpoint C — Core Journey

- [ ] First run → onboarding → Today berhasil offline.
- [ ] Quick log memenuhi target tap/time.
- [ ] Prediction engine lulus synthetic fixtures.
- [ ] Semua layar inti punya empty/error/low-confidence state.

### Phase 3 — Calendar, Reminders, Backup

#### Task 10: Calendar dan detail tanggal

**Acceptance criteria**

- [ ] Actual period, predicted period, fertile estimate, dan today berbeda secara visual + label.
- [ ] Tap tanggal membuka detail dan edit log.
- [ ] Month navigation dan jump-to-today tersedia.
- [ ] Kalender usable pada font besar/screen reader.

**Verification**

- Widget/golden tests light/dark/large font.
- E2E navigate and edit date.

**Dependencies:** Task 7, Task 8  
**Scope:** Large

#### Task 11: Local notification scheduler

**Acceptance criteria**

- [ ] Daily reminder, H-2 period, dan fertile-start dapat di-toggle.
- [ ] Permission hanya diminta setelah user mengaktifkan fitur.
- [ ] Sensitive content disembunyikan secara default.
- [ ] Reschedule idempotent dan timezone-aware.
- [ ] Tapping notification membuka context yang tepat.

**Verification**

- Scheduler unit tests dengan fake clock.
- Android/iOS device test.
- Permission denied/granted/timezone change tests.

**Dependencies:** Task 8, Task 9  
**Scope:** Large

#### Task 12: JSON export/import dan round-trip

**Acceptance criteria**

- [ ] Export memuat schemaVersion dan semua data inti.
- [ ] Import validate size/schema/date/range sebelum write.
- [ ] Replace dan merge punya conflict rule terdokumentasi.
- [ ] Import atomic; file invalid tidak mengubah data.
- [ ] Export terenkripsi dengan passphrase dan authenticated encryption.
- [ ] Passphrase tidak disimpan dan warning tampil sebelum share.
- [ ] Round-trip menghasilkan data semantik identik.

**Verification**

- Unit tests schema validator.
- Integration round-trip test.
- Corrupt/oversized/unknown-version fixtures.

**Dependencies:** Task 4, Task 5  
**Scope:** Large

### Checkpoint D — Data Portability

- [ ] Calendar end-to-end bekerja.
- [ ] Notification behavior diverifikasi di device.
- [ ] Export → delete → import test green.
- [ ] Tidak ada file temporary sensitif tertinggal setelah cancel/error.

### Phase 4 — Statistics, Settings, Hardening

#### Task 13: Statistics dan trends

**Acceptance criteria**

- [ ] Average, min/max, variation, dan 3/6/12-cycle trends tersedia.
- [ ] Insufficient-data state tidak menampilkan kesimpulan berlebihan.
- [ ] Chart accessible dengan text summary.

**Verification**

- Unit fixture tests.
- Widget tests chart semantics.

**Dependencies:** Task 8  
**Scope:** Medium

#### Task 14: Settings, theme, accessibility, dan app lock

**Acceptance criteria**

- [ ] Theme system/light/dark.
- [ ] Font scaling hingga 200% untuk critical flows.
- [ ] Reduced motion dan semantic labels.
- [ ] PIN/biometric lock feature-flagged bila belum stabil.
- [ ] Lock screen tidak membocorkan data sensitif.

**Verification**

- Accessibility audit.
- Device tests Android/iOS.
- Biometric unavailable/denied/retry tests.

**Dependencies:** Task 5, Task 9  
**Scope:** Large

#### Task 15: Security/privacy release gate

**Acceptance criteria**

- [ ] Dependency/SBOM audit selesai.
- [ ] Manifest/entitlement review selesai.
- [ ] Network inspector 0 request pada critical flows.
- [ ] DB plaintext scan gagal membaca data tanpa key.
- [ ] Tidak ada secret atau sensitive payload di logs.
- [ ] Privacy policy dan disclaimer final terpasang.
- [ ] Store privacy/data-safety declaration konsisten dengan audit.
- [ ] Permission justification dan target SDK review selesai.
- [ ] Encrypted export, uninstall/key-loss behavior, dan backup warning sudah diuji.
- [ ] Medical reviewer sign-off untuk insight, prediction, dan red-flag guidance.

**Verification**

- Security checklist signed off.
- Offline test pada device tanpa internet.
- Release build smoke test.

**Dependencies:** Task 3–14, Task 5b  
**Scope:** Large

### Checkpoint E — MVP Release Candidate

- [ ] `flutter analyze` clean.
- [ ] Unit/widget/integration tests green.
- [ ] Coverage ≥80% pada code dan behavior kritis.
- [ ] Critical E2E flows green.
- [ ] Performance cold start <2 detik pada target device.
- [ ] Privacy/security gate lulus tanpa critical/high issue.
- [ ] Final manual QA dan usability test minimal 5 pengguna.

## TDD Rules per Task

1. Tulis user journey dan test case terlebih dahulu.
2. Jalankan focused test untuk membuktikan RED yang relevan.
3. Implementasi minimum sampai GREEN.
4. Refactor dengan test tetap GREEN.
5. Jalankan coverage dan tambah test untuk branch kritis.
6. Jangan memperbaiki test agar cocok dengan implementasi yang salah.

## Safe Parallelization

Setelah Task 4 selesai, Task 6, Task 8, dan Task 13 dapat dikerjakan paralel jika domain contract tidak berubah. Task 10 dan Task 11 dapat paralel setelah prediction contract stabil. Task 3/4, migration, dan perubahan schema harus serial.

## Risiko Teknis

| Risiko | Mitigasi |
|---|---|
| SQLCipher package tidak kompatibel dengan Flutter target | Spike pada Phase 1, lock versi SDK/package sebelum fitur UI |
| Notification behavior berbeda Android/iOS | Device test sejak Task 11, bukan hanya mock |
| Prediction overclaim | Pure engine, confidence/range wajib, medical copy review |
| Import merusak data | Validate-then-transaction, fixture corrupt, rollback test |
| Dependency telemetry tersembunyi | Source review, dependency tree, manifest audit, network inspector |
| Font besar merusak quick log | Accessibility test setiap checkpoint UI |

## Open Decisions Sebelum Coding

- [x] Nama kerja “Siklus”; app identifier final ditentukan saat scaffold.
- [x] Target awal Android API 26+ dan iOS 15+; verifikasi terhadap package SQLCipher saat spike.
- [ ] Package SQLCipher yang dipilih setelah spike compatibility.
- [x] Encrypted export berbasis passphrase masuk MVP.
- [x] PIN/biometric masuk MVP bila tidak mengganggu key lifecycle; fallback lock tetap wajib aman.
- [ ] Medical reviewer dan owner approval untuk insight/disclaimer.

Keputusan awal yang sudah ditetapkan: red-flag guidance masuk MVP, notifikasi sensitive content off secara default, dan store/privacy compliance menjadi release gate.

## Pre-Build Gate

Sebelum Task 1 dijalankan, environment wajib memenuhi:

- [ ] Flutter stable terpasang dan `flutter doctor` tidak punya blocker Android/iOS.
- [ ] Dart berasal dari Flutter SDK yang sama.
- [ ] Android SDK/emulator tersedia untuk smoke test; Xcode diperlukan untuk iOS build.
- [ ] Git repository project dibuat, tetapi tidak boleh commit secret/signing key.
- [ ] SQLCipher candidate diuji pada Android dan iOS sebelum schema dikunci.
- [ ] Medical reviewer dan owner content ditunjuk sebelum content bundle final.
