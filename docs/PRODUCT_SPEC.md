# Pracfolio — Product Specification

## Problem and audience
TVET learners, apprentices, interns and learnership participants need a dependable way to record workplace tasks, dates, durations and evidence. Pracfolio is a personal practical-work logbook, not an LMS, accreditation platform or official institutional record system.

## Primary journey
1. Create a learner profile.
2. Add programme, training provider and workplace details.
3. Record a practical activity.
4. Add duration, category, reflection and optional evidence.
5. Review logged hours and activity history.
6. Export a report or backup.

## MVP requirements

### Profile
- Learner display name.
- Programme / qualification.
- Training provider and workplace.
- Start date and optional expected completion date.
- Profile edits must not erase log entries.

### Activity log
- Title, description, date, duration in minutes, category and reflection.
- Status: Draft, Submitted, Supervisor-confirmed.
- Optional supervisor name, role and confirmation note.
- Status labels describe learner-entered records; they are not cryptographic signatures or third-party verification.

### Evidence
- Attach images or documents selected by the learner.
- Copy selected files into app-private storage.
- Show attachment names and allow removal.
- Handle missing files gracefully.
- No evidence uploads.

### Dashboard and progress
- Total recorded hours, activity count and recent activities.
- Category breakdown.
- Progress is based only on learner-entered records; do not imply institutional approval.

### Export and data control
- Generate a PDF portfolio report.
- Export and restore a JSON backup.
- Allow deletion of individual activities and all local app data.
- Explain that exported/shared copies are outside the app's control.

## Non-goals
- Institution, lecturer or supervisor accounts.
- Cloud synchronisation.
- AI assessment or competency certification.
- Messaging, social feed or public profiles.
- Subscription payments or advertising.
- Official SETA, QCTO or provider compliance claims.

## UX direction
- LX Obsidian Labs identity: obsidian/charcoal surfaces, electric blue #2E6BFF, warm white text.
- Premium, calm, compact interface with clear hierarchy.
- Bottom navigation: Dashboard, Logbook, Progress, Settings.
- Useful empty states and direct add-activity action.
- Small Android devices and large text supported.

## Acceptance criteria
- Create, edit and delete activities offline.
- Records persist after app restart.
- Duration totals are accurate.
- Evidence remains accessible after restart and is removed with its parent activity.
- PDF includes profile, activities, dates, durations and totals.
- JSON backup restores without duplicate IDs.
- Empty, error, permission-denied and missing-file states are handled.
- No broad storage or network permission for offline MVP functionality.
