# AIPIK

AIPIK adalah period tracker offline-first untuk Android dan iOS. Data tubuh, kalkulasi, insight, dan reminder berjalan lokal tanpa akun, server, analytics pihak ketiga, atau iklan.

## Penjelasan

AIPIK (kerja nama: **Siklus**) membantu perempuan mencatat haid dan gejala harian, melihat prediksi siklus, dan memahami pola tubuh — semuanya disimpan di perangkat (database terenkripsi SQLCipher, key di Android Keystore / iOS Keychain). Tidak ada akun, tidak ada server, tidak ada network request.

Fitur utama:

- **Onboarding 4 tahap** — tanpa akun, selesai < 2 menit; input pola siklus & haid terakhir (boleh dilewati).
- **Ringkasan (Beranda)** — posisi siklus sekarang, perkiraan haid berikutnya + confidence (Tinggi/Sedang/Rendah), insight harian, dan aksi cepat.
- **Quick log** — tandai "haid mulai" dalam maksimal 3 tap, plus undo.
- **Log harian lengkap** — flow (ringan/sedang/deras/spotting), ~20 gejala, mood, energi, tidur, catatan bebas (maks. 1.000 karakter).
- **Kalender** — hari haid aktual (pattern beda) vs prediksi (outline) vs perkiraan masa subur (rentang terpisah); tap tanggal untuk detail/log.
- **Prediksi** — rata-rata berbobot 6 siklus terakhir, median untuk redam outlier, selalu pakai rentang + confidence + disclaimer ("bukan alat kontrasepsi").
- **Statistik** — rata-rata panjang siklus & lama haid, rentang, variasi, tren 3/6/12 siklus, distribusi gejala/mood.
- **Pengingat lokal** — reminder log harian (default 20.00), H-2 haid, awal masa subur; tanpa push server, isi sensitif bisa disembunyikan di lock screen.
- **Backup/restore terenkripsi** — export JSON dienkripsi passphrase, import atomik (validasi gagal = data tidak berubah), hapus semua data dengan konfirmasi.
- **Tema** — mode sistem/terang/gelap, ukuran teks ikut sistem (target 200%).

Prinsip: *local by default*, *prediction not certainty*, *fast logging tanpa shame/streak*, tanpa iklan/analytics.

## Cara Pakai

### Menjalankan aplikasi (developer)

```powershell
flutter pub get
flutter analyze
flutter test        # 41 test
flutter run         # butuh device/emulator Android; iOS butuh macOS + Xcode
```

Build APK: `flutter build apk --debug` / `flutter build apk --release`. Test coverage + ambang 80%: `./tool/coverage.ps1`.

### Menggunakan aplikasi (end user)

1. **Onboarding** — buka app → "Mulai tanpa akun" → isi tahun lahir (opsional, bisa Lewati) → panjang siklus & lama haid rata-rata (default 28 & 5 hari) → tanggal haid terakhir (atau "Belum ingat") → disclaimer prediksi → masuk ke Ringkasan.
2. **Hari pertama haid** — di Ringkasan, tap **"Haid mulai"**, pilih flow (ringan/sedang/deras/spotting), langsung tersimpan (bisa di-undo).
3. **Catat hari ini** — tap **"Catat hari ini"** untuk log lengkap: gejala, mood, energi, tidur, catatan. Status "Tersimpan di perangkat" muncul setelah autosave.
4. **Kalender** — lihat bulan berjalan; tap tanggal untuk detail log atau **"Catat tanggal ini"**; swipe antarbulan, tombol kembali ke hari ini. Hari haid aktual, prediksi, dan masa subur dibedakan lewat pattern/ikon + label.
5. **Prediksi & statistik** — kartu prediksi menampilkan rentang + confidence + "Kenapa hasilnya begini?"; tab Statistik menampilkan rata-rata, variasi, dan tren. Kalau data belum cukup, app menampilkan edukasi, bukan angka palsu.
6. **Pengingat** — di Pengaturan, aktifkan reminder (izin notifikasi diminta setelah kamu memilih mengaktifkan, bukan saat app pertama dibuka).
7. **Backup** — Pengaturan → export (buat file JSON terenkripsi dengan passphrase) atau import (pilih file, preview jumlah data, pilih replace/merge). Simpan file backup di tempat aman — tanpa file ini, data hilang saat uninstall.
8. **Hapus semua data** — Pengaturan → Privacy Center → hapus semua data; konfirmasi wajib, database & key ikut dihapus, tidak bisa dibatalkan.

Catatan penting: prediksi hanyalah **perkiraan** — bukan alat kontrasepsi dan bukan diagnosis medis. Aplikasi ini berfungsi penuh tanpa internet.

## Status

Implementasi fitur inti MVP sudah terhubung ke penyimpanan lokal terenkripsi: onboarding, ringkasan dan prediksi siklus, quick log dengan undo, log harian lengkap, kalender dan detail tanggal, statistik, tema, pengingat lokal, backup/restore terenkripsi, serta hapus semua data. Perubahan log langsung memperbarui ringkasan, kalender, dan statistik di sesi aplikasi.

Verifikasi di Windows pada 10 November 2026: `flutter analyze` bersih, 41 unit/widget tests lulus, dan handwritten Dart line coverage 83.31% (file Drift `*.g.dart` dikecualikan karena dihasilkan otomatis; coverage mentah semua file 61.26%). Jalankan `./tool/coverage.ps1` untuk mengulang test sekaligus memeriksa ambang 80%. APK Android debug dan release berhasil dibangun. APK release memakai debug signing untuk keperluan build lokal, bukan distribusi Play Store.

MVP belum release-ready. Estimasi masa subur, integrasi state Riverpod lintas fitur, pemeriksaan aksesibilitas/font skala besar, coverage 80%, uji perangkat Android/iOS (termasuk notifikasi), audit offline di perangkat, cold-start, review medis/privacy/legal, dan uji usability 5 orang masih perlu dituntaskan. Build iOS perlu macOS + Xcode.

## Quick Start

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

Untuk Android, Android SDK dan licenses harus tersedia. Untuk iOS build, gunakan macOS + Xcode.

## Documentation

- [`docs/master-spec.md`](./docs/master-spec.md) — canonical build source of truth.
- [`docs/index.md`](./docs/index.md) — peta dokumentasi.
- [`docs/prd/siklus-mvp-v1.md`](./docs/prd/siklus-mvp-v1.md) — scope dan requirement produk.
- [`docs/feature-flow.md`](./docs/feature-flow.md) — flow, state, data mapping, dan Definition of Ready/Done.
- [`docs/ui-ux-spec.md`](./docs/ui-ux-spec.md) — visual system dan interaction requirements.
- [`docs/ui-preview.html`](./docs/ui-preview.html) — prototype visual interaktif.
- [`docs/data-dictionary.md`](./docs/data-dictionary.md) — entity, field, enum, dan invariant.
- [`docs/test-matrix.md`](./docs/test-matrix.md) — test coverage plan.
- [`docs/content-safety.md`](./docs/content-safety.md) — medical copy contract.
- [`docs/privacy-threat-model.md`](./docs/privacy-threat-model.md) — threat model dan privacy controls.
- [`docs/release-checklist.md`](./docs/release-checklist.md) — release gate.
- [`docs/decisions/ADR-001-local-first-flutter-architecture.md`](./docs/decisions/ADR-001-local-first-flutter-architecture.md) — alasan keputusan arsitektur.
- [`docs/decisions/ADR-002-mvp-decision-lock.md`](./docs/decisions/ADR-002-mvp-decision-lock.md) — keputusan prediction, import, encryption, content, dan app lock.
- [`docs/decisions/ADR-003-no-ai-chat-in-mvp.md`](./docs/decisions/ADR-003-no-ai-chat-in-mvp.md) — keputusan tidak memakai AI chat di MVP.

## Product principles

- Local by default.
- Prediction, not certainty.
- Fast logging tanpa shame atau gamifikasi.
- Export/import sebagai recovery path.
- Accessibility dan medical safety sebagai release gate.

## Remaining approval gates

- Uji enkripsi dan notifikasi pada perangkat Android dan iOS; iOS perlu macOS + Xcode.
- Medical reviewer/content owner dan final Privacy Policy/legal review.
- Coverage minimal 80%, accessibility/usability, cold-start, dan audit deklarasi privasi/store.
