# PRD: AIPIK MVP

**Status:** Draft untuk review  
**Versi:** 1.0  
**Tanggal:** 9 November 2026  
**Platform:** Android dan iOS  
**Bahasa:** Bahasa Indonesia  

**Dokumen terkait:** [Feature Flow Blueprint](../feature-flow.md) · [UI/UX Spec](../ui-ux-spec.md) · [Requirements](../../REQUIREMENTS.md)

## 1. Ringkasan Eksekutif

Siklus adalah period tracker offline-first yang membantu pengguna mencatat haid dan kondisi harian, memahami pola yang tercatat, dan melihat prediksi berbasis rentang dengan confidence yang jujur.

Tujuan utama MVP: pengguna dapat menyelesaikan onboarding tanpa akun, mencatat haid dalam maksimal 3 tap, melihat kalender/pola/prediksi, dan memulihkan data melalui backup terenkripsi—tanpa data tubuh keluar dari perangkat.

Siklus harus terasa tenang, dewasa, hangat, dan privat. Produk tidak meniru identitas visual atau copy aplikasi period tracker lain.

## 2. Latar Belakang dan Masalah

Pengguna membutuhkan cara cepat untuk mencatat kondisi tubuh dan memperkirakan siklus berikutnya, tetapi banyak aplikasi terasa terlalu ramai, terlalu yakin terhadap prediksi, atau membuat data sensitif bergantung pada akun/cloud.

Siklus menyelesaikan masalah ini dengan:

- local-first storage tanpa akun, backend, analytics, ads, atau push service;
- logging cepat dengan detail opsional;
- prediksi berupa rentang + confidence + alasan;
- privacy yang terlihat sejak onboarding;
- export/import manual yang terenkripsi dan dapat diuji round-trip.

## 3. Target User

### Persona utama

- **Rani, 22:** siklus cukup teratur, ingin tahu perkiraan haid dan mencatat gejala tanpa form panjang.
- **Maya, 34:** siklus tidak teratur, membutuhkan pola dan rentang, bukan kepastian palsu.
- **Dewi, 41:** peduli privasi, membutuhkan font besar, insight singkat, dan kontrol data yang mudah dipahami.

### Non-target MVP

Diagnosis medis. Item lainnya diunlock sebagai P2 bertahap per ADR-004: Wave A lokal (pregnancy mode, perimenopause mode, partner mode, widget) dibangun langsung; Wave B (AI assistant, komunitas, akun/cloud sync, monetisasi, wearable, integrasi kesehatan) butuh ADR fitur + infrastruktur masing-masing.

## 4. Prinsip Produk

1. **Local by default:** data, kalkulasi, insight, dan reminder berjalan lokal.
2. **Prediction, not certainty:** hasil selalu memakai rentang dan confidence.
3. **Fast logging:** tindakan penting selesai dari satu tempat.
4. **No shame:** tidak ada streak, ranking, atau penalti karena lupa log.
5. **Recoverable data:** export/import adalah fitur utama.
6. **Accessible by default:** font besar, screen reader, kontras, pattern, dan reduced motion.
7. **Medical safety:** bukan diagnosis, bukan kontrasepsi, dan bukan jaminan ovulasi/kesuburan.

## 5. Scope Fitur

### P0 — Must Have

- [ ] Onboarding empat tahap tanpa akun.
- [ ] Ringkasan dengan fase, prediksi, confidence, CTA log, dan privacy status.
- [ ] Quick log haid mulai/masih berlangsung maksimal 3 tap.
- [ ] Daily log lengkap: flow, gejala, mood, energi, tidur, catatan.
- [ ] Kalender aktual, prediksi, fertile estimate, legenda, dan detail tanggal.
- [ ] Prediction engine deterministic dengan weighted average maksimal 6 siklus.
- [ ] Confidence dan explanation berdasarkan jumlah data, variasi, dan kelengkapan.
- [ ] Statistik 3/6/12 siklus dengan empty/insufficient-data state.
- [ ] Local notification untuk reminder log dan prediksi yang memenuhi confidence rule.
- [ ] Encrypted JSON export/import dengan replace dan merge.
- [ ] Privacy Center, delete all data, dan lifecycle key/database.
- [ ] Dark mode, font scaling, screen reader label, dan reduced motion.

### P1 — Should Have

- [ ] Biometric/PIN lock jika key lifecycle stabil.
- [ ] Notification deep link ke konteks log yang tepat.
- [ ] Content bundle insight versioned dengan medical review.
- [ ] Red-flag guidance umum dengan emergency disclaimer.

### P2 — Nice to Have

- [ ] Widget home screen.
- [ ] Shortcut quick log dari launcher.
- [ ] Export format tambahan setelah JSON terenkripsi stabil.
- [ ] AI assistant on-device hanya setelah safety, evaluation, dan privacy gate baru disetujui.

### AI scope decision

AI chat tidak masuk MVP. Insight MVP menggunakan content bundle lokal yang curated dan deterministic. Produk tidak memberi diagnosis, triage darurat, atau rekomendasi medis personal.

## 6. Informasi Arsitektur

- Flutter + Dart.
- Riverpod untuk state yang eksplisit dan immutable.
- GoRouter untuk onboarding, app shell, lock screen, dan notification deep link.
- Drift/SQLite dengan SQLCipher-compatible implementation.
- Database key acak di Android Keystore/iOS Keychain melalui secure storage.
- Local notifications tanpa push/backend.
- Tidak ada runtime network dependency, analytics, ads, crash SDK, remote config, atau telemetry.
- UI menggunakan repository/use-case boundary dan tidak membaca database langsung.

## 7. User Flows

### Flow A — First run dan onboarding

1. User membuka aplikasi.
2. Welcome menampilkan privacy promise: “Siklusmu tersimpan di perangkatmu.”
3. User dapat membuka Privacy Policy dan Disclaimer.
4. User memilih “Mulai tanpa akun”.
5. User mengisi tahun lahir opsional atau memilih “Lewati”.
6. User mengisi rata-rata panjang siklus, default 28 hari, valid 15–90.
7. User mengisi lama haid, default 5 hari, valid 1–14.
8. User memilih tanggal haid terakhir atau “Belum ingat”.
9. User melihat ringkasan input.
10. Disclaimer prediksi ditampilkan sebelum selesai.
11. User memilih “Masuk ke Siklus”.
12. Profile dan onboarding state tersimpan lokal.

**Failure states:** input invalid, back navigation, app ditutup di tengah flow, database locked, dan last period skipped. Onboarding tidak boleh auto-advance.

### Flow B — Quick log hari ini

1. User membuka Hari Ini.
2. User menekan “Haid mulai” atau “Masih haid”.
3. Bottom sheet menampilkan pilihan flow.
4. User memilih spotting/ringan/sedang/deras.
5. Entry disimpan atomik.
6. UI menampilkan “Tersimpan di perangkat” + “Batalkan”.
7. Dashboard memperbarui fase, cycle, prediksi, dan ringkasan.

**Acceptance:** selesai maksimal 3 tap dari dashboard, tidak memerlukan network, dan undo tidak meninggalkan data setengah tersimpan.

### Flow C — Daily log lengkap

1. User menekan “Catat hari ini”.
2. User memilih flow.
3. User membuka gejala bila diperlukan.
4. User memilih gejala dari chip multi-select.
5. User mengisi mood, energi, tidur, dan catatan opsional.
6. Catatan dibatasi maksimal 1.000 karakter.
7. Autosave menampilkan status lokal.
8. User dapat backfill tanggal lain.
9. Backfill membutuhkan konfirmasi sebelum mengubah siklus/prediksi.

### Flow D — Kalender

1. User memilih tab Kalender.
2. Header menampilkan sambutan, jam, dan status lokal.
3. User melihat ringkasan siklus berjalan dan fase.
4. User berpindah bulan melalui arrow atau swipe.
5. User membaca legenda aktual, perkiraan, dan hari ini.
6. User memilih tanggal.
7. Detail tanggal menampilkan log yang ada atau empty state.
8. User memilih “Catat tanggal ini”.
9. Setelah save, calendar marker dan detail diperbarui.

**Visual rule:** actual period, predicted period, fertile estimate, dan today wajib berbeda lewat kombinasi label, ikon, pattern, dan/atau outline; tidak boleh hanya warna.

### Flow E — Prediction

1. Hari Ini atau Kalender meminta prediction output.
2. Engine mengambil maksimal 6 siklus lengkap terbaru.
3. Engine menghitung weighted average dan robust spread.
4. Engine menghasilkan tanggal/rentang, confidence, dan explanation.
5. UI menampilkan prediction card dengan disclaimer kontekstual.
6. User dapat membuka “Kenapa hasilnya begini?”.
7. User dapat memilih “Edit data siklus”.

**Rules:** tidak ada prediksi palsu sebelum minimum data terpenuhi; confidence rendah memakai rentang lebih lebar; fertile window selalu “perkiraan kalender” dan bukan kontrasepsi.

### Flow F — Statistik

1. User memilih tab Statistik.
2. User melihat average cycle length dan period length.
3. User melihat min/max, variation, dan trend 3/6/12 siklus.
4. Jika data tidak cukup, user melihat edukasi dan CTA log—bukan kesimpulan.
5. Chart memiliki text summary dan semantic label.

### Flow G — Notifikasi lokal

1. User mengaktifkan reminder dari Atur.
2. App menjelaskan permission dan copy lock-screen.
3. Permission diminta setelah intent jelas.
4. App menjadwalkan reminder lokal secara idempotent.
5. Timezone change memicu reschedule.
6. Tap notification membuka Hari Ini atau context log.
7. Jika permission ditolak, UI memberi instruksi recoverable.

### Flow H — Backup, restore, dan delete

1. User membuka Atur → Backup & restore.
2. User memilih export.
3. User membuat passphrase.
4. App mengenkripsi payload JSON dengan KDF + authenticated encryption dari library tepercaya.
5. App menampilkan warning data kesehatan sensitif.
6. File dibuat lokal lalu share sheet dibuka.
7. Untuk import, user memilih file lewat file picker lokal.
8. App memvalidasi size, schema, tipe, range, dan versi.
9. App menampilkan preview jumlah data.
10. User memilih replace atau merge.
11. Import dijalankan atomik; invalid file tidak mengubah data lama.
12. Setelah delete all, app menghapus seluruh entitas dalam transaction lalu key database sesuai aturan lifecycle.

## 8. UI/UX Requirements

### Visual direction

- Quiet confidence: premium, tenang, dewasa, dan tidak infantil.
- Warm off-white/light surface, deep charcoal/dark surface.
- Muted terracotta sebagai primary accent.
- Sage untuk fase, plum untuk insight/statistik, amber untuk perhatian.
- Card radius 20–24 px; control radius 12–14 px; touch target minimal 48 dp.
- Custom rounded line icons; icon-only actions memiliki semantic label.
- Subtle orbit/ring motif untuk siklus, bukan dekorasi random.
- Glass effect hanya untuk konteks hierarchy/overlay; tidak dipakai di semua card.
- Motion 180–240ms, tidak menghambat logging, dan mematuhi reduced motion.

### Header global

- Sambutan berbasis waktu: pagi, siang, sore, malam.
- Jam lokal perangkat dalam format 24 jam.
- Privacy badge “Lokal” atau “Data tersimpan di perangkat”.
- Header tidak menampilkan data sensitif pada lock screen.

### Navigation

Bottom navigation: Ringkasan, Kalender, Statistik, Atur. Prediction tidak menjadi tab sendiri.

### Required screen states

Setiap halaman memiliki loading/skeleton, empty, normal, error recoverable, low-confidence, dark mode, font 200%, screen reader, notification denied, dan database locked state.

## 9. Domain dan Data

### Entitas inti

- Profile: birthYear opsional, average cycle/period length, timestamps.
- Cycle: start/end date, period length, source manual/inferred.
- FlowEntry: one entry per date, level none/spotting/light/medium/heavy.
- DailyLog: one log per date, symptom set, mood, energy, sleep, notes.
- Settings: notification, theme, lock, schema version.

### Data rules

- Semua ID UUID acak.
- LocalDate untuk tanggal siklus; timezone tidak menggeser tanggal log.
- Unique `(date)` pada DailyLog dan FlowEntry.
- Enum/range divalidasi di boundary dan database.
- Multi-table writes transactional.
- Notes/gejala tidak masuk logs/error payload.

## 10. Prediction Contract

Input: maksimal 6 completed cycles terbaru, cycle lengths, period lengths, completeness, dan outlier indicators.

Output:

```text
PredictionResult
- nextPeriodRange: LocalDateRange?
- fertileEstimateRange: LocalDateRange?
- confidence: high | medium | low
- cyclesUsed: int
- explanation: localized string key + parameters
- disclaimerKey: string
```

Minimum contract:

- Pure, deterministic, timezone-independent.
- Tidak menghasilkan output pasti ketika data belum cukup.
- Weighted average memberi bobot lebih besar pada siklus terbaru.
- Robust spread/median digunakan untuk variasi dan outlier.
- Confidence dipengaruhi jumlah siklus lengkap, variasi, dan data quality.
- Semua threshold ditulis sebagai constants dan diuji boundary-nya.

## 11. Success Metrics

### Primary

- ≥90% usability test users menyelesaikan onboarding tanpa bantuan dalam <2 menit.
- ≥90% usability test users menyelesaikan quick log dalam ≤3 tap dan ≤10 detik.

### Quality and safety

- 100% critical flows berjalan tanpa network request.
- 100% prediction output memiliki confidence dan disclaimer.
- ≥80% coverage untuk domain/prediction/import/security-critical code.
- 0 critical/high security findings terbuka untuk release candidate.
- Export → delete → import menghasilkan data semantik identik pada fixture valid.
- Invalid import mengubah 0 record lokal.

### Accessibility

- Critical flows usable pada font scaling 200%.
- Semua primary controls memiliki semantic label dan focus order logis.
- Actual/predicted/fertile state dapat dibedakan tanpa warna.

## 12. Non-Functional Requirements

- Cold start median <2 detik pada target Android mid-range.
- Navigasi dan calendar normal 60 fps.
- Portrait MVP.
- Offline operation penuh.
- Migration backwards-compatible minimal dua versi sebelumnya.
- Tidak meminta kontak, lokasi, kamera, microphone, atau gallery untuk MVP.
- Export/import temporary files dibersihkan saat complete, cancel, dan error.

## 13. Security and Privacy Acceptance

- Database tidak readable sebagai plaintext tanpa key.
- Key hanya di Keystore/Keychain.
- Tidak ada secret di repo atau logs.
- Android manifest/entitlements direview.
- Dependency allowlist dan transitive audit selesai.
- Network inspector 0 request pada onboarding, logging, calendar, prediction, export/import.
- Lock-screen notification generic secara default.
- Privacy Policy, Disclaimer, data-safety declaration, dan permission justification konsisten.

## 14. Dependencies and Release Gates

### Dependencies

- Flutter stable, Android SDK, Xcode untuk iOS build.
- SQLCipher-compatible Drift/SQLite implementation.
- Secure storage dan local notifications.
- File picker dan share sheet.
- Medical reviewer untuk insight, prediction copy, dan red flags.
- Legal/privacy review untuk target pengguna mulai usia 15 tahun.

### Release gates

1. Flutter analyze dan test green.
2. Unit/widget/integration coverage critical ≥80%.
3. Android/iOS device smoke test green.
4. Offline/network audit 0 request.
5. Security/privacy review tanpa critical/high open.
6. Medical reviewer sign-off.
7. Usability test minimal 5 pengguna.
8. Store privacy/data-safety review.

## 15. Locked MVP Decisions

- Prediction: 0 cycles shows education; 1 cycle produces broad low-confidence range; 2 cycles produces low/medium range; ≥3 consistent complete cycles may produce high confidence. High confidence is not medical certainty.
- Import merge: never silently overwrite local records; identical duplicates are skipped; conflicting IDs/dates keep local data and report conflicts; replace requires explicit confirmation.
- Database encryption: use Drift FFI `NativeDatabase` + `sqlite3` SQLite3MultipleCiphers build hook as the implementation candidate, with Android/iOS spike and runtime cipher verification before dependency lock.
- Content ownership: product owner owns release; content owner maintains versioned copy; qualified medical reviewer sign-off is mandatory before release candidate.
- Privacy Policy and Disclaimer: local-only/privacy lifecycle and medical limitations must be final-reviewed before release candidate; draft copy may be implemented before that gate.
- Biometric/PIN: P1 and feature-flagged until key lifecycle/recovery is stable; database encryption and generic notifications remain P0.

## 16. Open Questions

- [ ] Medical reviewer dan owner content.
- [ ] Final Privacy Policy dan target yurisdiksi/store.
- [ ] App identifier dan branding final.
- [ ] Spike encryption Android/iOS dan final dependency lock.

## 17. Definition of Done

Siklus MVP selesai bila seluruh P0 berjalan di Android target dan iOS target, flow kritis telah diuji offline, prediction/import/security-critical code memiliki coverage minimal 80%, privacy verification gate lulus, copy medis mendapat review, dan minimal 5 pengguna menyelesaikan onboarding serta quick log tanpa bantuan.
