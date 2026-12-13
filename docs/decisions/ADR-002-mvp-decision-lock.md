# ADR-002: Lock MVP prediction, import, encryption, content, and app-lock decisions

## Status

Proposed — product defaults locked for implementation; medical/legal approval remains a release gate.

## Date

9 November 2026

## Decision 1 — Prediction minimum data and confidence

| Data state | Output | Confidence |
|---|---|---|
| 0 completed cycles | No date; show education | none |
| 1 completed cycle | Broad range using profile estimate + recorded cycle | low |
| 2 completed cycles | Weighted-average range, widened for spread | low/medium |
| ≥3 completed cycles, low variation, complete dates | Narrower range | high |
| Any count with high variation, missing dates, or conflicting edits | Wider range + explanation | low/medium |

Exact numeric spread thresholds are constants owned by the prediction module and calibrated against synthetic fixtures. “High” is a data-consistency label, never a medical certainty label.

## Decision 2 — Import merge conflicts

- `replace` replaces supported entities only after preview and explicit confirmation.
- `merge` never silently overwrites an existing local record.
- Same ID + identical content: skip as duplicate.
- Same ID + different content: keep local by default and report a conflict.
- Same date + different ID for `DailyLog` or `FlowEntry`: keep local by default and report a conflict.
- Missing or invalid timestamps never decide a conflict.
- Per-record conflict editing is P1; choosing `replace` is the MVP resolution path.

## Decision 3 — Encrypted database implementation

Use Drift's FFI-based `NativeDatabase` with `sqlite3` configured to bundle SQLite3MultipleCiphers through the `sqlite3` build hook (`source: sqlite3mc`). Do not add the obsolete `sqlcipher_flutter_libs` package. Verify cipher availability at runtime and run Android/iOS encryption, open/reopen, and plaintext tests before locking dependency versions.

Rationale: current Drift encryption guidance recommends the FFI/native approach for new apps and documents the SQLite3MultipleCiphers hook. See [Drift encryption guidance](https://drift.simonbinder.eu/platforms/encryption/) and [Drift platform guidance](https://drift.simonbinder.eu/platforms/).

## Decision 4 — Medical reviewer and content ownership

- Product owner owns tone, scope, and release decision.
- Content owner maintains versioned insight, disclaimer, prediction, and red-flag copy.
- Medical reviewer is an external qualified reviewer, **TBD before release candidate**.
- No insight, red-flag guidance, or prediction copy is release-ready without review evidence.

## Decision 5 — Privacy Policy and Disclaimer

- Ship a local-only Privacy Policy and medical Disclaimer before release candidate.
- Privacy Policy covers stored data, local location, key lifecycle, export/share, delete, uninstall/key loss, permissions, and no-network behavior.
- Disclaimer states predictions are estimates, not diagnosis, not contraception, and cannot confirm ovulation/fertility/pregnancy.
- Legal/privacy owner is **TBD**; draft copy may be implemented but cannot be marked final without review.

## Decision 6 — Biometric/PIN lock

Treat biometric/PIN lock as P1 and feature-flag it until key lifecycle and recovery behavior are stable. MVP P0 still protects the database at rest, keeps notifications generic, and provides a safe locked/error state. Enabling app lock must not be required for core logging.

## Consequences

- Implementation can proceed without inventing unresolved behavior.
- Prediction and import tests can be written against stable contracts.
- Encryption compatibility remains an explicit spike, not an assumption.
- Medical/legal sign-off remains a hard release blocker.
