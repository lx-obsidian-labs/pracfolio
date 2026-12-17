# Pracfolio — Technical Architecture

## Application shape
Single-process Flutter Android application. Initial release has no server dependency and no account system.

## Layers
- Presentation: Flutter screens, navigation, forms and reusable widgets.
- Domain: profile, activity and attachment models; validation and duration calculations.
- Data: SQLite repository for structured records.
- File storage: app-private documents directory for evidence and generated exports.
- Export: PDF report generation and JSON backup/restore.

## Data model

### LearnerProfile
id, displayName, programme, trainingProvider, workplace, startDate, expectedEndDate, updatedAt.

### ActivityEntry
id, title, description, activityDate, durationMinutes, category, reflection, status, supervisorName, supervisorRole, confirmationNote, createdAt, updatedAt.

### EvidenceAttachment
id, activityId, displayName, localPath, mimeType, fileSizeBytes, createdAt.

## Persistence and file lifecycle
- Store structured records in SQLite.
- Store evidence in app-private storage.
- Generate safe filenames; retain original display name as metadata.
- Delete attachment files when the parent activity is deleted.
- On restore, validate schema and never trust arbitrary paths in imported JSON.
- Use transactions for multi-record restore.

## Privacy and security
- No network calls or third-party analytics in MVP.
- No advertising identifiers, account credentials or API keys.
- User-initiated export/share intentionally transfers data outside app-private storage.
- Explain that device loss, OS backup settings and shared copies are outside app control.
- Never describe learner-entered supervisor metadata as a verified digital signature.

## Quality strategy
- Unit tests: duration formatting, totals, validation and backup schema.
- Repository tests: CRUD, migrations and transaction rollback.
- Widget tests: validation, empty states, navigation and accessibility.
- Manual Android tests: restart persistence, picker cancellation, denied permissions, PDF share, backup restore, small screen and large text.

## Android permissions
Keep permissions minimal. Do not add INTERNET, broad media/storage permissions or CAMERA unless a shipped feature demonstrably requires them. Prefer Android system photo/document pickers.
