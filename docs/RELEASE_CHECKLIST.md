# Android Release Checklist

## Engineering gates
- [ ] Flutter stable SDK version recorded.
- [ ] flutter pub get succeeds.
- [ ] dart format --output=none --set-exit-if-changed . succeeds.
- [ ] flutter analyze has no errors.
- [ ] Unit and widget tests pass.
- [ ] Debug build installs and launches on a physical Android device.
- [ ] Release APK and AAB build successfully.
- [ ] Offline CRUD, persistence, evidence, PDF export and JSON restore tested.
- [ ] App icon, adaptive icon and splash screen reviewed.
- [ ] No secrets, debug logs or test data in release artifacts.
- [ ] Package ID, version and signing configuration reviewed.

## Privacy and Play Console
- [ ] Publish a public privacy policy URL before submission.
- [ ] Complete Data safety answers from final app behaviour.
- [ ] Complete content rating questionnaire.
- [ ] Set target audience and age group accurately.
- [ ] Provide accurate screenshots, feature graphic and store description.
- [ ] Declare app access requirements (MVP should not require login).
- [ ] Verify current Play target API and policy requirements before submission.
- [ ] Upload AAB to internal testing and verify install/update flow.
- [ ] Resolve pre-launch report issues.
- [ ] Promote to production only after owner approval.

A GitHub commit does not mean an APK/AAB has been built, tested, signed or published. Record the exact version, commit SHA, build output and test evidence for every release.
