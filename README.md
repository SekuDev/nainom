# nainom
Nainom - Your daily dose of care. Medi-app for filipino's

## Flutter Genesis (0.1.0)
Android-first prototype. Use fictional data only: local preferences are not encrypted, no background alarms are implemented, and clinical interactions are not assessed. The app cannot determine medication compatibility. Never use it as your sole reminder or medical reference.

GitHub Actions generates the Android platform files and runs tests before building a debug APK. Open Actions > Flutter Android > latest successful run > Artifacts. Debug APKs are not production signed; subsequent builds may require uninstalling the previous version, which deletes local data.

Local setup: Flutter 3.32.8, Java 17. Run `flutter create --platforms=android --org com.nainom --project-name app --no-pub /tmp/nainom-platform`, copy its android directory into this repo, then `flutter pub get`, `flutter test`, and `flutter run`. Do not commit real health information.
