# Pracfolio

**Every task. Every hour. Every proof.**

Pracfolio is an offline-first Android practical-work portfolio for TVET learners, apprentices, interns and learnership participants. It helps learners record workplace tasks, track practical hours, attach evidence and produce a shareable progress report.

## Product principles
- Learner-owned records; no institution integration required for the MVP.
- Offline-first: core records remain on the device.
- Lightweight, accessible and deliberately simple.
- Supervisor confirmation is recorded as learner-entered metadata; the app does not certify training or independently verify claims.
- No advertising, analytics SDK, account requirement or remote backend in the initial release.

## MVP scope
1. Learner profile and programme/workplace details.
2. Practical activity log with date, duration, category, notes and status.
3. Evidence attachments stored in app-private storage.
4. Hours and activity progress dashboard.
5. PDF report export and JSON backup/restore.
6. Local-data export and deletion controls.

## Current implementation status

The first source milestone is committed: Flutter app shell, LX dark theme, SQLite activity persistence, add/delete activity flow, dashboard metrics, category totals and an initial model test. Learner profile editing, evidence attachments, PDF export, JSON backup/restore and final Android packaging remain to be implemented and tested. Do not treat this milestone as a release-ready app.

## Technology
Flutter / Dart, SQLite local persistence, app-private evidence storage and locally generated PDF reports. Android is the first and only target for the MVP.

## Development
Install the Flutter stable SDK, then run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

See [Product specification](docs/PRODUCT_SPEC.md), [architecture](docs/ARCHITECTURE.md) and [release checklist](docs/RELEASE_CHECKLIST.md).

## Release truth
A source commit is not an APK release. Builds, signing and physical-device tests must pass before a release is called ready.
