# ADR-004: Unlock scope P2 — buka keputusan "bukan target MVP"

## Status

Accepted — 12 November 2026

## Context

Master-spec §3 dan PRD menetapkan P2 (AI chat, komunitas, wearable, pregnancy/perimenopause mode detail, partner mode, widget, monetisasi, integrasi kesehatan) sebagai "bukan target MVP". Product owner meminta unlock seluruh P2 dan melanjutkan pembangunan.

## Decision

1. **P2 diunlock.** Master-spec §3 "P2 — Bukan target MVP" dicabut dan diganti roadmap bertahap di bawah.
2. **Wave A — lokal penuh, tanpa infrastruktur, dibangun sekarang:**
   - pregnancy mode detail
   - perimenopause mode detail
   - partner mode (read-only lokal / export ringkasan)
   - widget beranda
3. **Wave B — butuh infrastruktur/key/akun product owner, butuh ADR fitur masing-masing sebelum implementasi:**
   - AI chat (provider LLM + API key + consent; wajib memenuhi syarat "Future consideration" ADR-003: threat model, medical safety policy, model evaluation, red-team test, preferensi on-device)
   - komunitas (backend + akun)
   - akun/cloud sync
   - monetisasi (akun Play/App Store + produk IAP)
   - wearable dan integrasi kesehatan pihak ketiga (Health Connect/HealthKit + device)
4. **Non-negotiable yang tetap berlaku:**
   - Wave A wajib lokal-first, tanpa network request.
   - Diagnosis medis tetap non-target permanen (PRD).
   - Medical review tetap release gate untuk semua copy medis (pregnancy, perimenopause, AI).
   - P0 checklist + privacy gate tetap wajib lulus sebelum Wave B mulai.
5. **ADR-003 tetap Accepted untuk konteks MVP-nya**, tetapi tidak lagi menjadi penghalang Wave B selama syarat "Future consideration" terpenuhi.

## Consequences

- Scope melebar; P0 selesai tidak otomatis membuka Wave B — Wave B punya gate sendiri.
- Wave B (komunitas, monetisasi, AI chat) tidak dapat diselesaikan di lingkungan dev lokal tanpa akun/key dari product owner.
- Setiap fitur Wave A tetap butuh test dan content review untuk copy medisnya.
