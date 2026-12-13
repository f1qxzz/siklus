# Siklus — Release Checklist

## Product and content

- [ ] PRD, feature flow, and UI/UX spec match shipped behavior.
- [ ] Medical reviewer sign-off for insight, prediction, and red flags.
- [ ] Privacy Policy and Disclaimer final.
- [ ] Store data-safety/privacy declaration matches behavior.
- [ ] Copy lint has no forbidden claims.

## Build and quality

- [ ] `flutter analyze` clean.
- [ ] Unit/widget/integration tests green.
- [ ] Critical coverage ≥80%.
- [ ] Android debug/release smoke test.
- [ ] iOS device/simulator smoke test.
- [ ] Cold start and 60fps checks on target device.

## Privacy and security

- [ ] No unapproved network/analytics/ads/crash SDK.
- [ ] Manifest/entitlements and permissions justified.
- [ ] Database unreadable without key.
- [ ] Key stored only in platform secure storage.
- [ ] No notes/symptoms/keys in logs.
- [ ] Lock-screen content generic by default.
- [ ] Export encrypted, warning shown, temp files cleaned.
- [ ] Invalid import leaves existing data unchanged.
- [ ] Delete all and key-loss behavior tested.

## Accessibility and UX

- [ ] Font scaling up to 200% on critical flows.
- [ ] Screen reader navigation for calendar and controls.
- [ ] Contrast and touch targets meet requirements.
- [ ] Reduced-motion behavior verified.
- [ ] Empty/error/low-confidence/locked states recoverable.
- [ ] Usability test with at least 5 users complete.
