# Siklus — Test Matrix

| Area | Unit | Widget | Integration/device | Security/accessibility |
|---|---|---|---|---|
| Onboarding | range/date validator | all steps, skip, disclaimer | first run persistence | semantics, 200% font |
| Quick log | flow mapping, undo state | ≤3 tap, autosave | DB transaction | no sensitive logs |
| Full log | symptom/range/notes | chip selection, counter | backfill rollback | keyboard/focus order |
| Prediction | weighted average, spread, confidence | card states | fixture round-trip | disclaimer/low-confidence |
| Kalender | date mapping, marker state | month/detail/empty | edit date | screen reader per date |
| Statistik | averages/trends | empty/chart states | migration fixtures | text chart summary |
| Notifications | schedule/idempotency | settings toggles | Android/iOS device | lock-screen privacy |
| Export/import | schema/crypto/merge | preview/error | round-trip/delete/restore | temp-file cleanup |
| Delete/lock | key lifecycle | confirmation/retry | reopen/key loss | app switcher privacy |

## Required test categories

- Happy path, boundary, invalid input, cancellation, retry, and interrupted operation.
- No real network in unit/integration tests.
- Synthetic fixtures only; no production health data.
- Test order independent and deterministic.
- Critical domain/import/security code target coverage ≥80%.

## Release smoke flow

1. Install clean build.
2. Complete onboarding offline.
3. Quick log in ≤3 taps.
4. Open calendar and edit a date.
5. View prediction and explanation.
6. Open statistics.
7. Enable/deny notification permission.
8. Export encrypted backup.
9. Delete all data.
10. Import backup and verify semantic equality.
