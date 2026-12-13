# Siklus — Privacy Threat Model

## Assets

- Cycle dates and predicted dates.
- Flow, symptoms, mood, energy, sleep, and notes.
- Database key and encrypted export passphrase-derived material.
- Notification content and local temporary files.

## Threats and controls

| Threat | Control | Verification |
|---|---|---|
| Database file read directly | SQLCipher/encryption at rest | plaintext scan without key |
| Device borrowed while open | app lock, background privacy | lifecycle/device test |
| Lock-screen disclosure | generic notifications, hide sensitive default | notification test |
| Export shared accidentally | passphrase encryption + warning | export UX test |
| Corrupt/malicious import | size/schema/range validation + atomic transaction | corrupt fixtures |
| Dependency telemetry | allowlist, source/manifest review | dependency/network audit |
| Sensitive data in logs | redaction boundary | log inspection test |
| Key lost/uninstall | clear lifecycle copy, manual encrypted backup | key-loss test |
| Unauthorized network | no runtime client + inspector | 0-request critical flow |

## Out of scope

Secure deletion from flash wear-leveling cannot be guaranteed. Product copy must say “best effort” and explain that encrypted export is the recovery path.

## Release evidence

- Dependency tree/SBOM.
- Android manifest and iOS entitlements review.
- Network inspection report.
- Database plaintext scan.
- Log redaction test.
- Export/import and key lifecycle test report.
