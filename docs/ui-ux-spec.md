# Siklus — UI/UX Specification

Status: draft v1

Dokumen ini menjadi source of truth visual dan interaction sebelum implementasi Flutter.

## Product feel

Quiet confidence: tenang, dewasa, hangat, privat, dan fungsional. Siklus tidak memakai visual pink-infantil, gamifikasi, streak, ranking, confetti, atau ilustrasi tubuh yang invasif.

## Visual tokens

```text
Light background: #F8F5F0
Light surface:    #FFFCF8
Dark background:  #1D1B1A
Dark surface:     #292625
Terracotta:       #8F473A
Sage:             #5B6F5F
Plum:             #74566E
Text primary:     #292524
Text inverse:     #FFF9F4

Spacing: 4, 8, 12, 16, 24, 32
Radius: 12 (controls), 20 (cards), 28 (hero)
Touch target: minimum 48dp
Typography: product UI uses a readable sans stack (Avenir Next / Segoe UI / Roboto / system); display headlines may use a restrained serif for warmth. Scale 12/14/16/20/28 with relaxed line height.
Motion: 180–240ms, ease-out; respect reduced-motion
```

Color never carries meaning alone. Flow, prediction, fertile estimate, confidence, and errors always include text, icon, or pattern.

## Navigation

Bottom navigation has four destinations:

1. Ringkasan — current cycle, prediction, quick log, insight.
2. Kalender — month view, date detail, actual and estimated markers.
3. Statistik — recorded patterns, trends, symptom/mood summaries.
4. Pengaturan — privacy, backup, notifications, accessibility, app lock.

Prediction remains visible from Ringkasan and Kalender; it is not a separate tab.

## Screen blueprints

### Welcome and onboarding

Flow: Welcome & privacy → tahun lahir opsional → pola siklus → haid terakhir → review → Hari ini.

- One decision per screen; no auto-advance.
- Progress indicator and explicit back/skip controls.
- Primary CTA: “Mulai tanpa akun”.
- Privacy promise: “Siklusmu tersimpan di perangkatmu.”
- Before completion show medical disclaimer and a concise summary of inputs.

### Hari ini

Top-to-bottom hierarchy:

1. Header with neutral greeting and privacy status.
2. Hero card: “Hari ke-8 siklus” and phase label.
3. Prediction card with date range, confidence text, and “Kenapa?” affordance.
4. Primary CTA: “Catat hari ini”.
5. Quick actions: “Haid mulai” and “Masih haid”.
6. Today log summary: flow, symptoms, mood, energy, sleep.
7. One local insight with “Kenapa aku melihat ini?”.

### Quick log

Use a bottom sheet with chips and large targets. The shortest path is:

`Haid mulai → flow → autosave`

Show “Tersimpan di perangkat” and an undo action. Full log uses progressive disclosure and supports backfill with confirmation.

### Kalender

- Today has a ring and accessible label.
- Actual period uses solid/pattern marker and “aktual”.
- Prediction uses outline/tint and “perkiraan”.
- Fertile estimate uses a separate pattern and “perkiraan kalender”.
- Tap date opens detail sheet with log and “Catat tanggal ini”.
- Include month navigation, jump-to-today, and text legend.

### Prediksi

Show range, confidence, number of cycles used, variation explanation, edit-data action, and contextual disclaimer. If data is insufficient, show education instead of a precise date.

### Statistik

Use “pola yang tercatat”, never “normal/tidak normal”. Include average, shortest/longest, variation, 3/6/12-cycle trend, recorded days, and accessible text summaries for charts.

### Pengaturan and Privacy Center

Group settings into notifications, privacy/security, backup/restore, theme, accessibility, app lock, legal content, version/dependency disclosure, and delete-all-data.

Destructive actions explain consequences before confirmation. Delete is transactional and reports whether data remains unchanged after an error.

## Required UI states

Every primary screen must cover loading/skeleton, empty, normal, error-recoverable, low-confidence, dark mode, 200% text, screen reader, notification permission denied, and locked database.

## Copy rules

- Prefer “perkiraan”, “pola yang tercatat”, and “bisa berbeda tiap orang”.
- Never use “hari aman”, “pasti ovulasi”, “pasti subur”, or “terlambat berarti hamil”.
- Errors state the action and data safety, e.g. “File tidak cocok dengan format Siklus. Data kamu belum berubah.”
- No symptom or note details in default lock-screen notifications.

## Acceptance checklist

- Onboarding can finish in under 2 minutes without an account.
- Quick period log completes in at most 3 taps.
- Confidence and prediction disclaimer are visible wherever prediction appears.
- Actual, predicted, and fertile markers are distinguishable without relying on color.
- Critical flows work at 200% font scale and with screen readers.
- Empty, error, low-confidence, locked, and permission-denied states have recovery actions.
