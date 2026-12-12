# nainom
Nainom - Your daily dose of care. Medi-app for filipino's

## Continuum Plus 0.4.0
Android-first experimental Flutter prototype. Use fictional data only. Storage is not encrypted. TimeCore supports opt-in approximate Android schedule notifications and a diagnostic notification. Delivery is unverified and may be late or fail. Do not rely on it for real medication reminders. SafetyCore only compares exact ingredient text and cannot determine medication compatibility. Never use the app as your sole reminder or medical reference.

KnowledgeCore searches US DailyMed product labels on demand. Search text is sent to DailyMed; never enter personal information. Results are not verified for Philippine products and do not constitute clinical advice.

GitHub Actions generates Android platform files and installs the native TimeCore bridge, analyzes and tests Dart, and builds a debug APK. Open Actions > Flutter Android > latest successful run > Artifacts. Debug APKs are not production signed; installing another build may require uninstalling the old one, deleting local data. Do not commit health information or signing keys.

See docs/ROADMAP.md for release gates.
