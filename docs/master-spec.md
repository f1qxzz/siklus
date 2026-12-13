# AIPIK — Master Build Specification

**Status:** Build-ready setelah approval gates  
**Versi:** 1.0  
**Tanggal:** 9 November 2026  
**Platform:** Android + iOS  
**Brand name:** AIPIK  
**App identifier:** `id.aipik.app`  
**Selected icon direction:** B — Inner Bloom.  
**Bahasa:** Bahasa Indonesia  

> Dokumen ini adalah ringkasan final untuk implementasi. Detail historis dan checklist lengkap tetap ada di PRD, Feature Flow, UI/UX Spec, Data Dictionary, Test Matrix, ADR, dan Release Checklist.

## 1. Product Definition

Siklus adalah period tracker offline-first yang membantu pengguna mencatat haid/kondisi harian, memahami pola yang tercatat, dan melihat prediksi berbasis rentang + confidence.

### Non-negotiables

- Tidak ada akun, backend, cloud sync, analytics, ads, crash SDK, remote config, push service, atau runtime network request.
- Data tubuh, kalkulasi, insight, dan reminder berjalan lokal.
- Prediksi bukan diagnosis, bukan kontrasepsi, dan bukan jaminan ovulasi/kesuburan/kehamilan.
- Tidak ada streak, ranking, penalti, atau copy yang menyalahkan user.
- Export/import terenkripsi adalah recovery path utama.
- Accessibility, privacy, security, dan medical review adalah release gates.

## 2. Target User

- User 15–45 tahun yang membutuhkan pencatatan cepat dan privat.
- User dengan siklus teratur yang ingin melihat perkiraan.
- User dengan siklus tidak teratur yang membutuhkan rentang dan pola, bukan kepastian palsu.
- User yang membutuhkan font besar, insight singkat, dan kontrol data yang jelas.

## 3. MVP Scope

### P0 — Build sekarang

1. Onboarding tanpa akun.
2. Ringkasan: fase, prediction, confidence, quick log, insight, privacy status.
3. Quick log haid maksimal 3 tap.
4. Full daily log: flow, 25 symptom codes, mood, energy, sleep, notes.
5. Kalender actual/prediction/fertile estimate + detail tanggal.
6. Prediction engine deterministic maksimal 6 siklus.
7. Statistik 3/6/12 siklus.
8. Local notification dan notification deep link.
9. Encrypted JSON export/import replace/merge.
10. Privacy Center dan delete all.
11. Dark mode, 200% font, screen reader, reduced motion.

### P1 — Setelah P0 stabil

- Biometric/PIN app lock, feature-flagged.
- Insight bundle versioning dan red-flag guidance final.
- Per-record import conflict editor.

### P2 — Diunlock (ADR-004, 12 November 2026)

Wave A — lokal penuh, dibangun sekarang:

- Pregnancy mode detail, perimenopause mode detail, partner mode (read-only lokal), widget.

Wave B — butuh infrastruktur/key/akun product owner + ADR fitur masing-masing:

- AI chat, komunitas, akun/cloud sync, monetisasi, wearable, integrasi kesehatan pihak ketiga.

Diagnosis medis tetap non-target permanen. Medical review tetap gate untuk semua copy medis. P0 checklist wajib lulus sebelum Wave B mulai.

## 4. Navigation and Pages

Bottom navigation:

1. **Ringkasan** — kondisi siklus saat ini, prediction, quick log, insight.
2. **Kalender** — month view, markers, phase strip, date detail.
3. **Statistik** — averages, variation, trends, recorded pattern.
4. **Atur** — privacy, notifications, backup, theme, accessibility, app lock.

Prediction tetap terlihat dari Ringkasan dan Kalender, bukan tab terpisah.

### Global header

```text
Selamat malam
Senin, 12 Mei                         21.55 · Lokal
```

Greeting mengikuti jam lokal perangkat. Jam adalah informasi sekunder. Privacy badge selalu terlihat.

## 5. Core User Flows

### First run

`Welcome & privacy → tahun lahir opsional → pola siklus → haid terakhir → review/disclaimer → Ringkasan`

Onboarding memiliki 4 tahap data, skip yang aman, back navigation, no auto-advance, dan submit atomik.

### Quick log

`Ringkasan → Haid mulai/Masih haid → pilih flow → autosave → snackbar saved + undo → refresh prediction/calendar/statistics`

Target: ≤3 tap dan ≤10 detik.

### Full log

`Catat hari ini → flow → symptoms → mood → energy → sleep → notes → autosave`

Backfill tanggal membutuhkan konfirmasi jika mengubah inferred cycle atau prediction.

### Kalender

`Kalender → bulan/phase strip → tap tanggal → detail bottom sheet → Catat tanggal ini/edit log`

Actual, prediction, fertile estimate, dan today wajib dibedakan dengan label + icon/pattern/outline, bukan warna saja.

### Prediction

`valid completed cycles → maksimal 6 terbaru → weighted average → robust spread → confidence → range + explanation + disclaimer`

### Backup

`Atur → Backup & restore → export passphrase → encrypted JSON → warning → local share`

Import selalu: `file picker → size/schema/type/range validation → preview → replace/merge → atomic transaction → summary`.

## 6. Locked Product Decisions

### Prediction baseline

| Data | Output |
|---|---|
| 0 completed cycles | Edukasi; tidak ada tanggal |
| 1 cycle | Rentang lebar, confidence rendah |
| 2 cycles | Weighted range, confidence rendah/sedang |
| ≥3 consistent complete cycles | Range lebih sempit, confidence bisa tinggi |
| High variation/missing/conflict | Range diperlebar + explanation |

Confidence adalah label kualitas data, bukan kepastian medis. Threshold numerik ditulis sebagai constants dan diuji dengan synthetic fixtures.

### Import merge

- Tidak pernah silent overwrite.
- Identical duplicate: skip.
- Conflict ID/date: keep local + report conflict.
- Replace: preview + explicit confirmation.
- Per-record resolution: P1.

### Encryption

Kandidat final: Drift FFI `NativeDatabase` + `sqlite3` SQLite3MultipleCiphers build hook. Runtime cipher check, Android/iOS open/reopen, migration, dan plaintext scan wajib lulus sebelum dependency lock.

### AI boundary

MVP tidak memakai AI chat. Insight memakai content bundle lokal, curated, versioned, dan deterministic. AI hanya mungkin P2 setelah safety evaluation, medical review, red-team, dan privacy decision baru.

### App lock

Biometric/PIN adalah P1 dan feature-flagged. Database encryption, generic notifications, dan safe locked/error state tetap P0.

## 7. Domain Contract

Entities:

- `Profile`: optional birth year, average cycle/period length.
- `Cycle`: start/end, period length, manual/inferred source.
- `FlowEntry`: unique date + none/spotting/light/medium/heavy.
- `DailyLog`: unique date + symptoms/mood/energy/sleep/notes.
- `Settings`: notification, theme, lock, schema version.

Rules:

- UUID random; bukan device ID.
- LocalDate tidak bergeser oleh timezone.
- Boundary validation sebelum repository write.
- Foreign keys, unique dates, enum/range constraints.
- Multi-table write wajib transaction.
- Notes/symptoms/key/database path tidak boleh masuk logs.

## 8. Architecture Contract

- Flutter + Dart.
- Riverpod immutable state.
- GoRouter navigation/deep links.
- Drift repository/use-case boundary.
- SQLite3MultipleCiphers encryption candidate.
- Secure storage: Android Keystore/iOS Keychain.
- Local notifications only.
- Feature-first folders: `app`, `core`, `features`, `shared`.
- Pure prediction engine tanpa dependency widget/timezone UI.

## 9. UI/UX Contract

### Visual language

- Quiet confidence: warm, mature, calm, private.
- Warm off-white/light surface; deep charcoal/dark surface.
- Muted terracotta primary; sage phase; plum insight/statistics; amber attention.
- Sans readable untuk seluruh UI; serif tidak wajib dan hanya boleh dipakai untuk display headline jika konsisten.
- Card radius 20–24 px; control radius 12–14 px; touch target ≥48 dp.
- Glass hanya untuk hero/overlay/detail/privacy context, bukan semua card.
- Inline/custom line icons dengan semantic labels.
- Motion 180–240ms; reduced motion mematikan dekorasi non-esensial.

### Required states every page

Loading/skeleton, empty, normal, error-recoverable, low-confidence, dark mode, 200% font, screen reader, permission denied, database locked, dan recovery action.

## 10. Safety and Content Contract

Allowed: “perkiraan”, “pola yang tercatat”, “bisa berbeda tiap orang”, “berdasarkan data yang kamu masukkan”.

Forbidden: “hari aman”, “pasti ovulasi”, “pasti subur”, “terlambat berarti hamil”, diagnosis, triage darurat, dan treatment/dose advice tanpa review.

Medical reviewer eksternal wajib sign off prediction copy, insight, fertile-window copy, dan red-flag guidance sebelum release candidate.

## 11. Test Contract

- Unit: validation, prediction, confidence, merge, schema, crypto boundary, notification scheduling.
- Widget: onboarding, quick log, calendar states, statistics empty/chart, settings, semantics.
- Integration: database open/reopen, migrations, transaction rollback, export/import round-trip, delete/key lifecycle.
- Device: Android/iOS offline, notification permission/deep link, app lifecycle, font 200%.
- Security: dependency/network audit, manifest/entitlement review, plaintext scan, log redaction.
- Target: critical domain/import/security code coverage ≥80%.

## 12. Release Gates

1. `flutter analyze` clean.
2. Unit/widget/integration tests green.
3. Android/iOS smoke flow green.
4. Network inspector shows 0 request on critical flows.
5. Encrypted DB and export/import evidence complete.
6. No critical/high security finding open.
7. Medical reviewer sign-off complete.
8. Privacy Policy, Disclaimer, store data-safety declaration, and permission justification consistent.
9. Usability test: ≥5 users complete onboarding and quick log without help.

## 13. Approval Gates Before Build

- [ ] Encryption spike Android/iOS and dependency lock.
- [ ] Named medical reviewer and content owner.
- [ ] Privacy/legal review and final Privacy Policy/Disclaimer.
- [x] Select final brand name: AIPIK.
- [ ] Confirm `id.aipik.app` availability/ownership for Android and iOS.
- [x] Select icon direction B — Inner Bloom.
- [x] Produce color, mono, and reversed SVG variants.
- [ ] Complete small-size optical review, platform exports, and trademark review.
- [ ] Final launch copy and store target.

Once these four gates are approved, implementation can proceed task-by-task from `tasks/plan.md` without reopening product behavior decisions.
