# Siklus — Content and Medical Safety Contract

## Status

Draft — medical reviewer belum ditunjuk.

## Allowed language

- “perkiraan”
- “pola yang tercatat”
- “bisa berbeda tiap orang”
- “berdasarkan data yang kamu masukkan”
- “pertimbangkan berkonsultasi dengan tenaga kesehatan”

## Forbidden claims

- “hari aman”
- “pasti ovulasi”
- “pasti subur”
- “terlambat berarti hamil”
- diagnosis atau klaim sebab-akibat medis tanpa review
- saran suplemen/dosis sebagai pengobatan

## Context rules

- Prediction card selalu menampilkan confidence dan disclaimer.
- Fertile window selalu disebut “perkiraan kalender” dan bukan kontrasepsi.
- Low-confidence output memakai rentang lebih lebar dan tidak memakai tanggal tunggal.
- Red-flag page memberi arahan umum, bukan diagnosis atau triage.
- Kondisi darurat diarahkan ke layanan darurat setempat.

## Review workflow

1. Content owner membuat copy dan source note.
2. Medical reviewer memeriksa akurasi, risiko salah tafsir, dan red flags.
3. Product owner menyetujui tone dan localization.
4. Copy diberi `contentVersion`.
5. Release checklist memverifikasi bundle yang masuk build.

## Privacy copy

Default lock-screen notification tidak boleh menampilkan flow, gejala, mood, catatan, fertile estimate, atau tanggal sensitif.
