# Siklus — Feature Flow Blueprint

**Status:** Draft untuk finalisasi sebelum coding  
**Relasi:** melengkapi [PRD Siklus MVP](./prd/siklus-mvp-v1.md) dan [UI/UX Spec](./ui-ux-spec.md)

Dokumen ini menjelaskan hubungan antar fitur, state, data, dan feedback UI. Setiap fitur dianggap selesai jika flow normal, empty, error, low-confidence, locked, dan recovery-nya sudah ditentukan.

## 1. Information Architecture

```text
App launch
├── First run
│   └── Onboarding → Review → Hari Ini
├── Returning user
│   ├── App lock (jika aktif) → Hari Ini
│   └── Hari Ini
└── Notification deep link
    ├── Hari Ini / Quick Log
    └── Detail tanggal Kalender

Hari Ini
├── Prediction detail
├── Quick Log
├── Full Log
└── Insight detail

Kalender
└── Date detail → Full Log / Backfill

Statistik
└── Metric detail / recorded pattern

Atur
├── Notifications
├── Backup & Restore
├── Privacy Center
├── App Lock
├── Theme & Accessibility
└── Delete All Data
```

## 2. Feature-to-Data Map

| Fitur | Read | Write | UI owner | Output downstream |
|---|---|---|---|---|
| Onboarding | Profile, Settings | Profile, Settings, optional Cycle | Onboarding | Hari Ini state |
| Quick Log | Cycle, FlowEntry | Cycle, FlowEntry, DailyLog summary | Hari Ini | Prediction, Kalender, Statistik |
| Full Log | DailyLog, FlowEntry | DailyLog, FlowEntry | Log bottom sheet | Kalender, Statistik, Insight |
| Prediction | Cycle, Profile | Tidak ada | Hari Ini, Kalender | Reminder, explanation |
| Kalender | Cycle, FlowEntry, DailyLog, Prediction | Backfill log | Kalender | Detail tanggal |
| Statistik | Cycle, DailyLog | Tidak ada | Statistik | Pattern insight |
| Notifications | Settings, Prediction | Settings, schedules | Atur | OS notification |
| Backup | Semua entitas | File lokal / semua entitas saat import | Atur | Recovery summary |
| Privacy/Delete | Semua entitas, key state | Semua tabel + key lifecycle | Atur | Empty/onboarding state |

## 3. Global State Model

### Application state

- `firstRun`: onboarding belum selesai.
- `ready`: database terbuka dan data siap.
- `locked`: app lock aktif atau database belum unlock.
- `keyMissing`: database key tidak tersedia; data tidak dianggap recoverable tanpa backup valid.
- `recoverableError`: database/file/permission error yang dapat dicoba ulang.

### Data confidence state

- `noData`: belum ada cycle/log.
- `insufficient`: ada data tetapi belum memenuhi minimum prediction.
- `low`: prediksi tersedia, tetapi variasi tinggi atau data tidak lengkap.
- `medium`: data cukup dengan variasi yang masih dapat dijelaskan.
- `high`: beberapa cycle lengkap dengan variasi rendah.

### Feedback contract

Semua mutation menampilkan salah satu hasil berikut:

- `saved`: “Tersimpan di perangkat”.
- `undone`: data dikembalikan ke state sebelumnya.
- `unchanged`: data tetap aman karena validasi/error.
- `recoverableError`: pesan actionable + retry.
- `destructiveCompleted`: ringkasan data/key yang dihapus.

## 4. Detailed Feature Flows

### 4.1 Onboarding

| Step | UI | Validasi | Save point |
|---|---|---|---|
| Welcome | Privacy promise, policy, disclaimer | Tidak ada | Setelah CTA mulai |
| Context | Birth year opsional | Tahun wajar atau skip | Setelah lanjut |
| Cycle pattern | Cycle length + period length | 15–90 dan 1–14 | Setelah lanjut |
| Last period | Date picker atau belum ingat | LocalDate valid | Setelah lanjut |
| Review | Ringkasan + disclaimer | Semua input valid | Submit atomik |

Jika app ditutup di tengah onboarding, state terakhir boleh dipulihkan lokal, tetapi user tetap dapat kembali dan mengubah input sebelum submit.

### 4.2 Quick Log

```text
Hari Ini
  → Haid mulai / Masih haid
  → Flow picker
  → Save atomic
  → Snackbar saved + Undo
  → Recompute cycle/prediction
  → Refresh Hari Ini, Kalender, Statistik
```

Quick log tidak membuka full form secara otomatis. Full log adalah pilihan lanjutan.

### 4.3 Full Log dan Backfill

- Flow: none, spotting, light, medium, heavy.
- Symptoms: multi-select, pilihan terlihat selected dan dapat dibatalkan.
- Mood/energy: 1–5 dengan label teks, bukan warna saja.
- Sleep: 0–24 jam dengan step 0,5.
- Notes: maksimum 1.000 karakter, counter terlihat.
- Backfill: date picker → preview perubahan → confirm → transaction.

Backfill yang mengubah inferred cycle atau prediction harus menjelaskan dampaknya sebelum disimpan.

### 4.4 Kalender

State kalender:

- **Normal:** bulan, phase strip, markers, legend, selected date detail.
- **No data:** kalender tetap tersedia dengan CTA “Catat tanggal pertama”.
- **Low confidence:** rentang lebih lebar dan label “perkiraan”.
- **Date selected:** detail log atau empty state.
- **Large text:** calendar grid tetap scrollable secara internal tanpa page overflow.

Interaksi:

1. Swipe atau arrow pindah bulan.
2. Tombol “Hari ini” kembali ke local date perangkat.
3. Tap tanggal membuka detail bottom sheet.
4. Tap marker aktual membuka flow dan log pada tanggal itu.
5. Tap prediction membuka explanation, bukan langsung dianggap aktual.

### 4.5 Prediction

```text
Input cycles
  → Filter completed/valid cycles
  → Ambil maksimal 6 terbaru
  → Weighted average
  → Median/robust spread
  → Confidence classification
  → Date range + explanation
  → UI disclaimer
```

Output tidak boleh tampil sebagai tanggal tunggal jika spread melewati threshold. Fertile estimate tidak boleh menggunakan copy yang menyiratkan kontrasepsi atau kepastian ovulasi.

### 4.6 Statistik

Komponen:

- average cycle length;
- average period length;
- shortest/longest;
- variation;
- trend 3/6/12 cycles;
- recorded days;
- symptom/mood distribution jika data cukup.

Setiap chart memiliki text summary. Saat data kurang, tampilkan “Belum cukup data untuk melihat pola ini” dan CTA logging.

### 4.7 Notifications

```text
Atur reminder ON
  → Explain permission/privacy
  → Request OS permission
  → Permission granted? schedule idempotently : show recovery instruction
```

Default copy lock-screen generic. Detail flow, symptom, notes, dan prediction range sensitif tidak ditampilkan ketika hide-sensitive aktif.

### 4.8 Backup, Restore, Delete

Export:

1. Validasi database ready.
2. Serialize schema version + data.
3. Derive key dari passphrase memakai KDF library tepercaya.
4. Encrypt + authenticate.
5. Tulis temporary file lokal.
6. Warning sensitive data.
7. Share sheet.
8. Hapus temp file saat sukses, cancel, atau error.

Import:

1. File picker lokal.
2. Cek size ≤10 MB.
3. Decrypt/authenticate.
4. Validasi schema/date/range/enum.
5. Preview jumlah record.
6. Pilih replace atau merge.
7. Commit atomic transaction.
8. Tampilkan recovery summary.

Delete all:

1. Jelaskan konsekuensi.
2. Minta konfirmasi eksplisit.
3. Hapus seluruh tabel dalam transaction.
4. Hapus database key setelah database berhasil dihapus.
5. Kembali ke first-run state.

## 5. Page Review Checklist

### Hari Ini

- [ ] Header punya greeting, jam lokal, dan privacy badge.
- [ ] Phase, prediction range, confidence, dan CTA terlihat tanpa scroll panjang.
- [ ] Quick log ≤3 tap.
- [ ] Summary dan insight punya empty state.

### Kalender

- [ ] Month navigation dan jump-to-today.
- [ ] Phase strip dan selected date detail.
- [ ] Actual/prediction/fertile/today dibedakan dengan label + pattern.
- [ ] Calendar usable pada screen reader dan font 200%.

### Statistik

- [ ] Metric card tidak memakai normal/tidak normal.
- [ ] Chart punya text summary.
- [ ] Trend 3/6/12 cycle.
- [ ] Empty/insufficient-data state punya CTA.

### Atur

- [ ] Privacy Center terlihat sebagai entry utama.
- [ ] Notification permission diminta contextually.
- [ ] Backup/restore dan delete all mudah ditemukan.
- [ ] Theme, font, reduced motion, app lock, dan legal content tersedia.

## 6. Additional Requirements Before Coding

### AI and recommendation boundary

- [x] MVP menggunakan insight curated lokal, bukan AI chat.
- [x] Insight dipilih melalui aturan deterministik dan memiliki content version.
- [ ] AI future scope memerlukan safety evaluation, medical review, red-team test, dan privacy decision baru.

### Product decisions

- [x] Prediction minimum data dan confidence baseline.
- [x] Confidence behavior dan range widening baseline.
- [x] Merge conflict rules yang tidak silent overwrite.
- [x] P1 boundary untuk biometric/PIN.
- [ ] Final app name, identifier, icon, dan launch copy.

### Content and safety

- [ ] Medical reviewer ditunjuk sebelum release candidate.
- [ ] Insight bundle diberi owner dan version.
- [ ] Forbidden-claim lint dibuat.
- [ ] Red-flag and emergency copy direview.
- [ ] Privacy Policy dan Disclaimer final.

### Technical verification

- [ ] SQLite3MultipleCiphers/Drift encryption spike Android/iOS.
- [ ] Encrypted export library dan KDF decision.
- [ ] Migration fixtures untuk setiap schema version.
- [ ] Notification device test Android/iOS.
- [ ] Network inspector 0 request.
- [ ] Dependency/transitive telemetry audit.

### Design verification

- [ ] Figma/Open Design source of truth disepakati.
- [ ] Tokens dipetakan ke Flutter ThemeData.
- [ ] Component inventory dibuat.
- [ ] Dark mode dan 200% font review.
- [ ] Motion/reduced-motion review.
- [ ] Usability test script untuk 5 pengguna.

## 7. Definition of Ready

Implementasi fitur boleh dimulai jika feature flow memiliki: tujuan, entry point, happy path, empty/error/recovery state, data read/write, privacy impact, accessibility behavior, acceptance criteria, dan test cases.

## 8. Definition of Done Per Fitur

- [ ] UI normal/empty/loading/error/low-confidence selesai.
- [ ] Domain/use-case dan repository boundary selesai.
- [ ] Validation boundary dan transaction selesai.
- [ ] Unit + widget/integration test sesuai risiko.
- [ ] Offline behavior diverifikasi.
- [ ] Tidak ada sensitive data di logs.
- [ ] Copy dan disclaimer sesuai content contract.
- [ ] Flutter analyze/test green.
