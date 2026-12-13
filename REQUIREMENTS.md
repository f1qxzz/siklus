# Siklus — Product Requirements Document (MVP)

**Status:** Draft untuk approval  
**Versi:** 1.0  
**Platform:** Android dan iOS  
**Bahasa MVP:** Indonesia  
**Prinsip utama:** Data tubuh pengguna tidak pernah keluar dari perangkat.

## 1. Ringkasan Produk

Siklus adalah aplikasi period tracker offline-first untuk perempuan Indonesia usia 15–45 tahun. Aplikasi membantu pengguna mencatat haid dan gejala harian, melihat prediksi siklus, memahami pola tubuh, dan mengekspor backup manual—tanpa akun, cloud sync, iklan, analytics pihak ketiga, atau network call.

Siklus boleh terasa familiar seperti aplikasi period tracker modern: kalender visual, ringkasan fase, insight, statistik, dan reminder. Pembeda UI/UX-nya:

- privacy terlihat dan dipahami sejak layar pertama, bukan disembunyikan di settings;
- bahasa Indonesia yang hangat, tidak menghakimi, dan tidak over-medical;
- prediksi selalu disertai tingkat keyakinan dan alasan sederhana;
- tidak memakai gamifikasi yang membuat pengguna merasa gagal karena lupa log;
- visual tenang, dewasa, dan fungsional—bukan meniru warna, layout, ikon, atau copy produk lain.

## 2. Sasaran dan Non-Sasaran

### Sasaran MVP

1. Pengguna dapat menyelesaikan onboarding tanpa akun dalam kurang dari 2 menit.
2. Pengguna dapat menandai haid hari ini dalam maksimal 3 tap dan 10 detik.
3. Pengguna dapat melihat prediksi berikutnya, masa subur, dan riwayat siklus.
4. Pengguna dapat memahami bahwa prediksi bukan diagnosis dan bukan alat kontrasepsi.
5. Pengguna dapat backup, hapus, lalu restore data secara utuh tanpa server.
6. Tidak ada network request selama aplikasi digunakan.

### Tidak termasuk MVP

AI assistant, komunitas, akun, cloud sync, monetisasi, iklan, wearable, mode pasangan, pregnancy mode detail, perimenopause mode, integrasi kesehatan pihak ketiga, dan diagnosis medis.

### Guardrail tambahan sebelum rilis

- Target usia mulai 15 tahun membutuhkan review store policy dan legal/privacy flow untuk pengguna minor.
- Aplikasi tidak mengumpulkan nama lengkap, email, nomor telepon, kontak, lokasi, atau tanggal lahir lengkap.
- Insight dan edukasi harus melalui medical reviewer sebelum masuk release bundle.
- Sediakan red-flag guidance umum untuk menganjurkan konsultasi tenaga kesehatan; guidance bukan diagnosis atau triage darurat.

## 3. Prinsip Produk

- **Local by default:** semua data, kalkulasi, insight, dan reminder berjalan lokal.
- **Consent by design:** izin notifikasi diminta saat konteksnya jelas, bukan saat launch pertama.
- **Prediction, not certainty:** hasil prediksi memakai rentang, confidence, dan disclaimer.
- **Fast logging:** tindakan penting bisa dilakukan dari satu tempat tanpa membuka banyak form.
- **Accessible by default:** font dapat diperbesar, kontras memadai, label tidak bergantung warna.
- **No shame:** lupa mencatat bukan “streak break” atau penalti.
- **Recoverable data:** export/import adalah fitur kelas satu, bukan menu tersembunyi.

## 4. Persona dan Skenario Utama

### Persona

- **Rani, 22:** siklus cukup teratur, ingin tahu kapan haid datang dan menyimpan catatan gejala.
- **Maya, 34:** siklus tidak teratur, ingin melihat pola tanpa klaim kepastian palsu.
- **Dewi, 41:** peduli privasi, membutuhkan font besar, insight singkat, dan kontrol data yang jelas.

### Skenario kritis

1. First run → onboarding → beranda.
2. Hari pertama haid → tandai mulai haid.
3. Log cepat → flow, gejala, mood, energi, tidur, catatan.
4. Kalender → pindah bulan → buka detail tanggal.
5. Prediksi → lihat tanggal/rentang, confidence, dan penjelasan.
6. Statistik → lihat rata-rata dan variasi siklus.
7. Export → hapus seluruh data → import → validasi data kembali.
8. Reminder lokal → buka aplikasi dari notifikasi → log cepat.

## 5. Scope Fitur dan Requirement Fungsional

### 5.1 Onboarding empat tahap

**Langkah 0 — Welcome dan privacy promise**

- Copy utama: “Siklusmu tersimpan di perangkatmu.”
- Jelaskan: tanpa akun, tanpa server, tanpa analytics pihak ketiga.
- Tampilkan link Privacy Policy dan Disclaimer medis.
- CTA: “Mulai tanpa akun”.

**Langkah 1 — Tahun lahir (opsional)**

- Input tahun lahir dengan pilihan “Lewati”.
- Validasi rentang wajar; jangan memaksa tanggal lahir lengkap.
- Data hanya dipakai untuk konteks lokal jika dibutuhkan, bukan profil iklan.

**Langkah 2 — Pola siklus**

- Panjang siklus rata-rata: default 28 hari, rentang 15–90 hari.
- Lama haid rata-rata: default 5 hari, rentang 1–14 hari.
- Copy: “Kalau belum yakin, pakai perkiraan. Nanti bisa disesuaikan.”

**Langkah 3 — Haid terakhir**

- Pilih tanggal mulai haid terakhir.
- Tombol “Belum ingat” boleh menyelesaikan onboarding, tetapi prediksi ditunda/diturunkan confidence-nya.
- Setelah selesai, tampilkan ringkasan input dan CTA “Masuk ke Siklus”.

**Wajib:** disclaimer singkat sebelum selesai onboarding: “Prediksi Siklus hanya perkiraan dan bukan alat kontrasepsi atau diagnosis medis.”

### 5.2 Beranda

Beranda harus menjawab tiga hal dalam 3 detik: posisi siklus sekarang, perkiraan kejadian berikutnya, dan aksi paling penting hari ini.

Komponen:

- header: sapaan netral + ikon privacy status;
- kartu fase saat ini: “Hari ke-8 siklus · Fase folikular”;
- kartu prediksi: “Perkiraan haid berikutnya 12–16 Mei”;
- confidence chip: Tinggi / Sedang / Rendah dengan teks, bukan warna saja;
- CTA utama “Catat hari ini”;
- quick action “Haid mulai” / “Haid masih berlangsung”;
- insight harian statis berdasarkan fase;
- ringkasan log hari ini: flow, gejala, mood, energi, tidur;
- disclaimer prediksi dapat diakses dari kartu prediksi.

### 5.3 Log harian

Target: log penting maksimal 3 tap; log lengkap maksimal 10 detik untuk pengguna yang sudah terbiasa.

**Mode cepat**

- tap “Haid mulai” atau “Masih haid”;
- pilih flow: ringan / sedang / deras / spotting;
- simpan otomatis setelah pilihan utama.

**Mode lengkap**

- Flow: tidak ada, spotting, ringan, sedang, deras.
- Gejala 20–25 item: kram, sakit punggung, sakit kepala, pusing, mual, payudara sensitif, kembung, diare, sembelit, jerawat, kulit berminyak, lelah, sulit fokus, nafsu makan naik, nafsu makan turun, mengidam, hot flush, keputihan, nyeri panggul, insomnia, mudah marah, cemas, sedih, libido berubah, gejala lain.
- Mood: sangat buruk, buruk, netral, baik, sangat baik.
- Energi: sangat rendah sampai sangat tinggi.
- Tidur: jam tidur 0–24 dengan step 0,5 jam.
- Catatan bebas: maksimum 1.000 karakter, tersimpan lokal.
- Tanggal dapat diedit untuk backfill; perubahan tanggal harus dikonfirmasi.

**UX log**

- gunakan bottom sheet/chip, bukan form panjang;
- pilihan yang sudah dipilih terlihat jelas dan bisa diubah;
- autosave dengan status “Tersimpan di perangkat”;
- tidak menampilkan streak, ranking, atau pesan yang menyalahkan.

### 5.4 Kalender

- Tampilan bulan dengan penanda hari ini.
- Hari haid aktual memakai pattern/ikon yang berbeda dari prediksi.
- Prediksi haid memakai outline atau tint, tidak disamakan dengan data aktual.
- Masa subur ditampilkan sebagai rentang estimasi terpisah.
- Tap tanggal membuka detail log dan tombol “Catat tanggal ini”.
- Swipe antarbulan dan tombol “Kembali ke hari ini”.
- Legenda selalu tersedia dalam teks.
- Jika confidence rendah, kalender menampilkan rentang lebih lebar dan label “perkiraan”.

### 5.5 Prediksi

Prediksi tersedia setelah minimal satu siklus terdeteksi/tercatat. Sebelum itu tampilkan edukasi cara kerja, bukan angka palsu.

Output:

- estimasi mulai haid berikutnya;
- rentang prediksi, bukan satu tanggal tunggal jika variasi tinggi;
- estimasi masa subur dengan disclaimer lebih kuat;
- confidence: tinggi, sedang, rendah;
- “Kenapa hasilnya begini?” menjelaskan jumlah siklus, rata-rata, dan variasi;
- tombol “Edit data siklus”;
- disclaimer permanen: “Prediksi ini bukan alat kontrasepsi dan tidak dapat memastikan ovulasi, kesuburan, atau kondisi medis.”

Algoritma MVP:

- gunakan maksimal 6 siklus terakhir;
- weighted average dengan bobot lebih besar untuk siklus terbaru;
- gunakan median/robust spread untuk mengurangi pengaruh outlier;
- confidence dipengaruhi jumlah siklus lengkap, variasi panjang siklus, dan kelengkapan log;
- jangan membuat prediksi ovulasi yang tampak presisi jika data tidak mendukung;
- semua kalkulasi deterministik dan unit-tested.

### 5.6 Insight harian

- Konten curated lokal, versioned di aplikasi, tanpa AI dan tanpa request jaringan.
- Berdasarkan fase dan konteks umum: hidrasi, istirahat, gerak ringan, pencatatan gejala.
- Hindari klaim pengobatan, diagnosis, atau sebab-akibat yang berlebihan.
- Hindari saran suplemen/dosis tanpa rujukan medis.
- Sediakan “Kenapa aku melihat ini?” dan “Jangan tampilkan insight ini lagi”.
- Konten harus direview oleh medical reviewer sebelum rilis.

### 5.7 Statistik

- rata-rata panjang siklus;
- rata-rata lama haid;
- rentang terpendek–terpanjang;
- variasi siklus;
- tren 3/6/12 siklus;
- jumlah hari tercatat;
- distribusi gejala dan mood jika data cukup;
- state kosong yang edukatif jika data belum cukup.

Jangan menampilkan “normal/tidak normal” sebagai diagnosis. Gunakan copy: “pola yang tercatat” dan “kapan sebaiknya konsultasi”.

### 5.8 Notifikasi lokal

Semua notifikasi dibuat dan dijadwalkan lokal. Tidak boleh memakai push notification atau backend.

Jenis:

1. **Reminder log harian:** jam default 20.00, dapat diubah, hari aktif dapat dipilih.
2. **H-2 haid:** hanya jika confidence minimal sedang; jika rendah gunakan “perkiraan haid mendekat”.
3. **Awal masa subur:** bahasa netral, tidak menyiratkan jaminan ovulasi.
4. **Haid terlambat dicatat:** opsional; jangan memakai bahasa panik.

Aturan UX:

- izin notifikasi diminta setelah user memilih mengaktifkan reminder;
- tidak ada notifikasi jika toggle global mati;
- notifikasi tidak menampilkan gejala atau catatan sensitif di lock screen secara default;
- opsi “Sembunyikan isi sensitif” tersedia;
- timezone mengikuti perangkat dan jadwal diperbarui saat timezone berubah;
- jadwal yang sudah lewat dibatalkan/reschedule secara idempotent;
- Android exact alarm hanya dipakai bila benar-benar diperlukan dan dijelaskan.

### 5.9 Export dan import

**Export**

- format JSON versi schema, UTF-8;
- file berisi profile, cycles, daily logs, settings non-rahasia, schemaVersion, exportedAt;
- file export dienkripsi dengan password/passphrase pengguna;
- share sheet hanya dipanggil setelah file dibuat lokal;
- tampilkan peringatan bahwa file export berisi data kesehatan sensitif.

**Import**

- file picker lokal, tanpa upload;
- validasi ukuran maksimum 10 MB, schema version, struktur, tipe tanggal, dan range angka;
- preview jumlah data sebelum import;
- mode replace atau merge dengan aturan konflik jelas;
- import atomik: gagal validasi berarti tidak ada data yang berubah;
- hasil import menampilkan ringkasan dan waktu pemulihan.

**Keamanan file backup**

- Encrypted export berbasis passphrase masuk MVP, bukan fitur lanjutan.
- Gunakan KDF modern dan authenticated encryption dari library tepercaya; jangan membuat kriptografi sendiri.
- Passphrase tidak disimpan oleh aplikasi dan tidak dapat dipulihkan oleh server.
- Tampilkan warning sebelum share: “File ini berisi data kesehatan sensitif.”
- File sementara export/import dibersihkan setelah selesai, cancel, atau error.

### 5.10 Pengaturan

- notifikasi dan jadwal;
- sembunyikan isi notifikasi;
- dark mode: sistem / terang / gelap;
- ukuran teks mengikuti sistem;
- biometric/PIN lock (Should have);
- export/import;
- privacy center;
- hapus semua data;
- disclaimer medis;
- privacy policy;
- versi aplikasi dan dependency disclosure.

## 6. Data Model

Semua identifier internal berupa UUID acak dan tidak berasal dari device ID.

```text
Profile
- id: UUID
- birthYear: int?              // opsional
- avgCycleLength: int          // 15..90
- avgPeriodLength: int         // 1..14
- createdAt, updatedAt: DateTime

Cycle
- id: UUID
- startDate: LocalDate
- endDate: LocalDate?
- periodLength: int?
- source: manual | inferred
- createdAt, updatedAt: DateTime

FlowEntry
- id: UUID
- cycleId: UUID?
- date: LocalDate
- level: none | spotting | light | medium | heavy

DailyLog
- id: UUID
- date: LocalDate
- symptoms: Set<SymptomCode>
- mood: 1..5?
- energy: 1..5?
- sleepHours: decimal?
- notes: string?
- createdAt, updatedAt: DateTime

Settings
- notificationsEnabled: bool
- dailyReminderEnabled: bool
- dailyReminderTime: LocalTime?
- periodReminderEnabled: bool
- fertileWindowReminderEnabled: bool
- hideSensitiveNotificationContent: bool
- biometricLockEnabled: bool
- themeMode: system | light | dark
- language: id
- schemaVersion: int
```

Database constraints: foreign key aktif, unique `(date)` untuk DailyLog dan FlowEntry, CHECK constraint untuk semua enum/range, transaction untuk operasi multi-tabel, migration test untuk setiap schema version.

## 7. UI/UX Direction

### Positioning visual

“Quiet confidence”: premium, lembut, jelas, dan tidak infantil. Feel-nya polished seperti aplikasi kesehatan konsumen kelas atas, tetapi tidak memakai identitas visual Flo.

### Sistem visual awal

- Base: warm off-white atau deep charcoal pada dark mode.
- Accent: terracotta/coral muted sebagai identitas Siklus.
- Supporting colors: sage untuk fase, plum untuk insight, amber untuk perhatian.
- Jangan menyampaikan makna hanya melalui warna; selalu sertakan label, ikon, atau pattern.
- Tipografi: sans-serif yang sangat terbaca, hierarchy 12/14/16/20/28 px, line-height lega.
- Radius kartu 20–24 px, tombol minimum 48 dp, spacing grid 4/8 dp.
- Ikon rounded yang konsisten; tidak menggunakan ikon seksualisasi atau ilustrasi tubuh yang invasif.

### Navigasi utama

Bottom navigation 4 tab:

1. **Ringkasan** — posisi siklus, log cepat, prediksi, dan insight.
2. **Kalender** — kalender dan detail tanggal.
3. **Statistik** — pola, tren, confidence.
4. **Pengaturan** — privacy, backup, notifikasi, aksesibilitas.

Prediksi tetap visible dari Ringkasan dan Kalender agar tidak menjadi tab terisolasi.

### State wajib setiap layar

- loading/skeleton;
- empty state;
- normal state;
- error lokal yang bisa dipulihkan;
- data confidence rendah;
- dark mode;
- font besar;
- screen reader labels;
- tanpa izin notifikasi;
- database terkunci.

### Copywriting

- Pakai “kamu/lo” hanya jika tone produk telah diputuskan; default MVP gunakan “kamu” yang hangat.
- Hindari kata “normal”, “subur pasti”, “aman”, “terlambat berarti hamil”.
- Gunakan “perkiraan”, “pola yang tercatat”, dan “bisa berbeda tiap orang”.
- Error harus actionable: “File tidak cocok dengan format Siklus. Data kamu belum berubah.”

### Medical safety copy

- Jangan gunakan “hari aman”, “pasti ovulasi”, “pasti subur”, atau “terlambat berarti hamil”.
- Fertile window selalu diberi label “perkiraan kalender” dan bukan metode kontrasepsi.
- Sediakan halaman “Kapan perlu mencari bantuan?” dengan red flags yang direview tenaga kesehatan.
- Untuk kondisi darurat, arahkan pengguna ke layanan darurat setempat; aplikasi tidak melakukan diagnosis.

## 8. Keamanan dan Privacy-by-Design

### Batasan arsitektur

- Flutter + Dart.
- Drift/SQLite untuk persistence.
- SQLCipher atau database encryption yang setara untuk at-rest encryption.
- Key database dibuat acak, disimpan di Android Keystore/iOS Keychain via secure storage.
- Tidak ada server, endpoint API, auth, Firebase, Analytics, Crashlytics, ads SDK, attribution SDK, atau remote config.
- Android manifest tidak mendeklarasikan `INTERNET` permission bila dependency/platform memungkinkan; bila toolchain memerlukannya, build gate harus memverifikasi tidak ada koneksi dan dokumentasikan alasannya.

### Key management

- generate key sekali saat first run menggunakan CSPRNG;
- simpan key hanya di Keystore/Keychain, bukan SharedPreferences/UserDefaults/plain file;
- jangan log key, DB path sensitif, notes, atau symptom details;
- backup key tidak ikut export JSON secara otomatis;
- saat reinstall tanpa backup key, data lokal dianggap tidak dapat dipulihkan—copy harus jelas.

### Data lifecycle

- hapus data memakai transaction untuk seluruh tabel, key database dihapus setelah database berhasil dihapus;
- clear cache/temp export setelah operasi selesai atau dibatalkan;
- gunakan secure deletion best effort, dengan penjelasan realistis bahwa flash storage dapat memakai wear leveling;
- screenshot/app switcher dapat diburamkan saat app lock aktif.
- Saat uninstall, clear storage, atau key hilang, data lokal tidak dapat dipulihkan tanpa encrypted export yang valid; copy harus menjelaskan ini sebelum pengguna menghapus data.

### Threat model minimum

- penyerang membuka file database langsung;
- perangkat dipinjam saat aplikasi terbuka;
- file export dibagikan ke aplikasi lain;
- dependency berisi telemetry tersembunyi;
- log/error membawa data sensitif;
- notifikasi membocorkan data di lock screen.

### Privacy verification gate

- static dependency audit: tidak ada package analytics/network yang tidak disetujui;
- Android/iOS network inspector saat cold start, onboarding, logging, calendar, export/import: 0 request;
- proxy/DNS test offline: fitur utama tetap jalan;
- database file inspection tanpa key tidak menghasilkan plaintext yang terbaca;
- unit test memastikan notes/symptoms tidak masuk log;
- manifest/entitlements review sebelum release;
- SBOM dan lockfile disimpan di release artifact;
- privacy policy menjelaskan data yang disimpan, lokasi, lifecycle, export, delete, dan kontak.
- store privacy/data-safety declaration harus konsisten dengan behavior aplikasi dan hasil audit.
- setiap release harus memiliki permission justification untuk notification, biometric, dan file picker.

## 9. Non-Functional Requirements

- cold start median < 2 detik pada Android mid-range target device;
- log cepat selesai < 10 detik;
- UI 60 fps pada navigasi dan kalender normal;
- aplikasi berfungsi penuh tanpa koneksi internet;
- crash-free session target ≥ 99.5% hanya jika metrik dihitung dari data lokal/QA, bukan SDK telemetry;
- font scaling minimal 200% tanpa kehilangan fungsi utama;
- kontras teks normal minimal WCAG AA;
- touch target minimum 48x48 dp;
- orientation portrait MVP;
- database migration backwards-compatible untuk minimal dua versi sebelumnya;
- aplikasi tidak meminta kontak, lokasi, kamera, mikrofon, atau galeri untuk MVP.

## 10. Accessibility Requirements

- semua ikon memiliki semantic label;
- kalender dapat dinavigasi screen reader per tanggal;
- status flow tidak hanya dibedakan warna;
- focus order logis;
- reduced motion mengikuti system setting;
- tidak ada auto-advance onboarding tanpa kontrol user;
- error dibacakan accessibility announcement;
- mode font besar diuji pada perangkat kecil.

## 11. Quality, Testing, dan Acceptance Criteria

### Test pyramid

- Unit: algoritma prediksi, confidence, validasi schema, merge/replace import, notification scheduling.
- Widget: onboarding, quick log, calendar states, disclaimer, delete confirmation, dark mode, semantics.
- Integration: Drift + SQLCipher open/close, key retrieval, export/import round trip, migration.
- E2E/device: onboarding, log ≤3 tap, notification deep link, app lock, offline operation.
- Security: dependency audit, manifest audit, network inspection, DB plaintext scan, log redaction.

### Acceptance criteria utama

- onboarding selesai < 2 menit tanpa akun;
- log “haid mulai hari ini” ≤3 tap dan ≤10 detik;
- prediksi baru tampil setelah ≥1 siklus dan confidence selalu visible;
- data siklus sintetis reguler menghasilkan error prediksi ≤ ±2 hari setelah data cukup;
- data sintetis tidak teratur tidak ditampilkan sebagai tanggal pasti;
- export → delete → import menghasilkan data semantik yang sama;
- import invalid tidak mengubah data lama;
- network inspector menunjukkan 0 request pada seluruh critical flow;
- file database tidak terbaca sebagai plaintext tanpa key;
- delete all menghapus data dan key sesuai desain;
- tidak ada SDK analytics/ads/crash reporting pihak ketiga;
- disclaimer tampil di onboarding, prediksi, dan konteks masa subur;
- ukuran teks besar dan screen reader tetap usable.

## 12. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Prediksi tidak akurat pada siklus tidak teratur | Keputusan pengguna keliru | Rentang, confidence, robust statistic, disclaimer, no contraception claim |
| Database/key hilang saat uninstall | Data tidak pulih | Jelaskan lifecycle, export manual, test backup restore |
| Notifikasi bocor di lock screen | Privasi terganggu | Generic copy default, hide sensitive content |
| Dependency menambahkan telemetry | Klaim privacy palsu | allowlist dependency, audit source/manifest, network test |
| Insight dianggap nasihat medis | Risiko kesehatan/regulasi | medical review, content policy, escalation copy |
| Import file berbahaya/rusak | Crash/data corruption | schema validation, size cap, atomic transaction |
| User menganggap fertile window kontrasepsi | Risiko tinggi | disclaimer kontekstual, hindari “safe days”, no certainty |
| Pengguna minor tidak memahami consent/privacy | Tinggi | data minimal, copy sederhana, legal/store review sebelum publish |
| File backup dibagikan tanpa sadar | Tinggi | encrypted export, warning sebelum share, no auto-cloud |
| Red flags medis dianggap diagnosis | Tinggi | medical review dan emergency disclaimer |

## 13. Definition of Done MVP

MVP dinyatakan selesai bila seluruh acceptance criteria lulus di Android target dan iOS target, coverage unit/integration kritis ≥80%, privacy verification gate lulus, security review tidak menemukan temuan critical/high terbuka, privacy policy dan disclaimer final tersedia, serta usability test minimal 5 pengguna menyelesaikan onboarding dan quick log tanpa bantuan.

## 14. Keputusan yang Perlu Di-approve

1. Nama kerja: **Siklus**.
2. Stack: Flutter + Drift/SQLite + SQLCipher + secure storage + local notifications.
3. Navigasi 4 tab: Ringkasan, Kalender, Statistik, Pengaturan.
4. Visual direction: quiet confidence dengan accent terracotta/coral, bukan clone identitas Flo.
5. Export JSON: replace dan merge; encrypted export berbasis passphrase masuk MVP.
6. PIN/biometric lock diprioritaskan masuk MVP jika spike key lifecycle stabil.
7. Medical review wajib sebelum insight, red-flag guidance, dan copy prediksi dirilis.
8. Red-flag guidance dan store/privacy compliance checklist wajib selesai sebelum release candidate.

## 15. UX Interaction Detail

### Privacy visibility

- Tampilkan status "Data tersimpan di perangkat" pada onboarding, Hari Ini, dan Privacy Center.
- Jelaskan konsekuensi export, delete, uninstall, dan kehilangan database key sebelum tindakan destructive.
- Jangan tampilkan notes, gejala, atau detail sensitif pada lock screen secara default.

### Prediction clarity

- Confidence selalu ditampilkan sebagai teks: Tinggi, Sedang, atau Rendah; warna hanya sebagai pendukung.
- Sertakan alasan singkat, misalnya jumlah siklus yang dipakai dan tingkat variasinya.
- Saat data belum cukup, tampilkan edukasi dan rentang perkiraan—jangan membuat tanggal presisi palsu.
- Disclaimer prediksi dan fertile window harus muncul dekat konteksnya, bukan hanya di halaman legal.

### Logging interaction

- Quick log menggunakan bottom sheet/chip dan selesai maksimal 3 tap.
- Setelah autosave, tampilkan status "Tersimpan di perangkat" dan opsi "Batalkan" untuk aksi utama.
- Backfill tanggal lampau membutuhkan konfirmasi sebelum memengaruhi siklus atau prediksi.
- Full log memakai progressive disclosure: ringkasan dulu, detail gejala dibuka saat diperlukan.

### States and feedback

- Setiap layar inti memiliki loading, empty, normal, error yang bisa dipulihkan, low-confidence, dark mode, dan font besar state.
- Empty state harus memberi konteks dan CTA yang jelas, bukan hanya menampilkan halaman kosong.
- Error harus actionable dan menjelaskan apakah data pengguna berubah atau tetap aman.
- Tidak ada streak, ranking, confetti, atau feedback yang menyalahkan pengguna.

### Visual and motion

- Gunakan visual quiet confidence: warm off-white/deep charcoal, muted terracotta, sage, plum, dan amber.
- Gunakan card radius 20–24 px, touch target minimal 48 dp, dan typography dengan ruang napas yang cukup.
- Actual period, prediction, dan fertile estimate wajib berbeda lewat pattern/ikon/label, bukan warna saja.
- Motion harus halus dan mengikuti reduced-motion system setting; tidak boleh menghambat quick log.

### Accessibility and medical safety

- Semua ikon, tanggal kalender, confidence, dan status autosave memiliki semantic label.
- Critical flow tetap usable pada font scaling sampai 200% dan screen reader.
- Copy memakai "pola yang tercatat" dan "perkiraan"; hindari klaim normalitas, kontrasepsi, diagnosis, atau kepastian ovulasi.

## 16. Implementation Sync Contract

Bagian ini menjadi checklist sinkronisasi antara requirements, domain, UI, dan test.

| User-facing capability | Domain/data source | Primary UI | Minimum verification |
|---|---|---|---|
| Onboarding | Profile, Settings, optional last-period date | Welcome + onboarding steps | Widget flow, validation boundaries, persisted completion |
| Quick log | Cycle, FlowEntry, DailyLog | Hari Ini + bottom sheet | ≤3 tap, autosave, undo, offline test |
| Cycle prediction | Completed cycles + prediction engine | Prediction card, calendar, statistics | Pure unit fixtures, confidence/explanation snapshot |
| Calendar | Cycle, FlowEntry, DailyLog, prediction output | Kalender + date detail | Actual/predicted/fertile distinction, large-font semantics |
| Daily reminders | Settings + local scheduler | Pengaturan + notification deep link | Permission timing, idempotent reschedule, generic lock-screen copy |
| Backup and restore | All local entities + schema version | Privacy Center / Settings | Encrypted round-trip, invalid import atomicity |
| Delete all data | All tables + database key | Privacy Center | Explicit confirmation, transaction, key deletion behavior |
| Statistics | Completed cycles + DailyLog | Statistik | Empty/insufficient data, 3/6/12-cycle summaries |

### Synchronization rules

- Setiap user-facing feature wajib memiliki domain source, primary UI state, dan test coverage sebelum dianggap selesai.
- UI tidak boleh membaca database langsung; gunakan repository/use-case boundary.
- Prediction engine harus pure dan deterministic; tanggal/waktu UI tidak boleh mengubah hasil secara tersembunyi.
- Semua write multi-tabel harus transactional dan memiliki rollback test.
- Setiap feature harus berjalan tanpa network request dan tidak boleh menambahkan telemetry.
- Copy prediction, insight, fertile window, dan red-flag guidance harus melalui medical review sebelum release.
- Perubahan schema, export format, atau conflict rule wajib memperbarui migration/import fixtures.
