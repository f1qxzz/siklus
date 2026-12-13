# ADR-003: Tidak memakai AI chat di MVP

## Status

Accepted — 9 November 2026

Dicabut sebagian oleh [ADR-004](./ADR-004-unlock-p2-scope.md) untuk scope P2; syarat "Future consideration" di bawah tetap berlaku sebelum AI chat diimplementasikan.

## Context

Siklus ingin memberi rekomendasi ringan tentang pencatatan dan self-care, tetapi target MVP wajib offline-first, tanpa network request, tanpa analytics, dan tidak boleh memberi diagnosis atau kepastian medis.

## Decision

MVP tidak memiliki AI chat. Insight menggunakan content bundle lokal yang curated, versioned, dan dipilih melalui aturan deterministik berdasarkan fase serta konteks umum yang aman.

Contoh output yang diperbolehkan:

- hidrasi dan istirahat umum;
- gerak ringan bila terasa nyaman;
- pengingat mencatat gejala;
- arahan umum untuk mencari bantuan tenaga kesehatan jika ada red flag yang sudah direview.

## Why not AI chat now

- AI chat berisiko menghasilkan diagnosis, overclaim, atau rekomendasi yang tidak aman.
- Model remote bertentangan dengan local-only/privacy promise.
- Model lokal akan menambah ukuran app, biaya QA, latency, battery impact, dan attack surface.
- Chat interface dapat membuat pengguna menganggap aplikasi sebagai tenaga kesehatan.
- Insight curated lebih mudah direview, dilokalkan, diuji, dan diaudit.

## Future consideration

AI hanya boleh dipertimbangkan sebagai P2 setelah ada threat model, medical safety policy, model evaluation, red-team test, consent yang jelas, dan opsi pemrosesan on-device yang kompatibel dengan privacy promise. AI tidak boleh menjadi diagnosis, triage darurat, atau metode kontrasepsi.

## Consequences

- MVP lebih kecil, deterministik, offline, dan mudah diverifikasi.
- Rekomendasi terasa terbatas tetapi lebih konsisten dan aman.
- Content owner dan medical reviewer menjadi dependency penting untuk insight bundle.
