# Siklus — Data Dictionary

## Classification

Semua data di bawah ini adalah data kesehatan pribadi yang disimpan lokal. Identifier internal berupa UUID acak dan bukan device ID.

## Entities

| Entity | Field | Type / range | Required | Notes |
|---|---|---|---|---|
| Profile | id | UUID | yes | Local identifier |
| Profile | birthYear | int? | no | Tidak menyimpan tanggal lahir lengkap |
| Profile | avgCycleLength | int 15..90 | yes | Input onboarding |
| Profile | avgPeriodLength | int 1..14 | yes | Input onboarding |
| Cycle | startDate | LocalDate | yes | Hari pertama haid |
| Cycle | endDate | LocalDate? | no | Dapat inferred/manual |
| Cycle | periodLength | int? 1..14 | no | Derived or manual |
| Cycle | source | manual/inferred | yes | Jangan disamakan dengan certainty |
| FlowEntry | date | LocalDate | yes | Unique per date |
| FlowEntry | level | none/spotting/light/medium/heavy | yes | Label + icon/pattern |
| DailyLog | date | LocalDate | yes | Unique per date |
| DailyLog | symptoms | Set<SymptomCode> | yes | Empty set valid |
| DailyLog | mood | int? 1..5 | no | Label teks |
| DailyLog | energy | int? 1..5 | no | Label teks |
| DailyLog | sleepHours | decimal? 0..24 | no | Step 0.5 |
| DailyLog | notes | string? max 1000 | no | Tidak boleh masuk logs |
| Settings | notificationsEnabled | bool | yes | Global toggle |
| Settings | dailyReminderTime | LocalTime? | no | Device timezone |
| Settings | hideSensitiveContent | bool | yes | Default true |
| Settings | biometricLockEnabled | bool | yes | Feature-flag jika belum stabil |
| Settings | themeMode | system/light/dark | yes | Local only |
| Settings | schemaVersion | int | yes | Migration gate |

## Enum catalogue

Symptoms: kram, sakit punggung, sakit kepala, pusing, mual, payudara sensitif, kembung, diare, sembelit, jerawat, kulit berminyak, lelah, sulit fokus, nafsu makan naik/turun, mengidam, hot flush, keputihan, nyeri panggul, insomnia, mudah marah, cemas, sedih, libido berubah, gejala lain.

Confidence: `high`, `medium`, `low`; confidence tidak boleh dipetakan hanya ke warna.

## Invariants

- LocalDate tidak boleh bergeser karena timezone.
- DailyLog dan FlowEntry unique berdasarkan date.
- Range dan enum divalidasi sebelum repository write.
- Foreign key aktif untuk relasi yang memang ada.
- Write multi-tabel wajib transaction dan rollback test.
