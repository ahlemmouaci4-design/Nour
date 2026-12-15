# NOUR – Flutter Android starter

This is the Flutter source code for the first native Android MVP of NOUR.

## Included in this MVP
- Faith and everyday habits
- Add habits and tasks
- Mark items complete / incomplete
- Filter habits (All / Faith / Daily)
- Daily progress percentage and basic statistics
- Arabic, French and English UI
- Light and dark themes
- Local persistence with `shared_preferences`

## Not included yet
- Scheduled notifications / alarms
- Cloud account and multi-device sync
- Automated cloud backup
- Home-screen widgets
- Monthly history / streak calculations
- Play Store signing and publishing

The app saves data locally on the device. Uninstalling the app or clearing its storage can remove that data. Add export/backup before public release.

## Requirements
Install Flutter SDK and Android Studio, then run `flutter doctor` and resolve the Android toolchain items.

Official guides:
- https://docs.flutter.dev/get-started/install
- https://developer.android.com/studio

## Create the Android project wrapper
From a terminal in the folder where you extracted this archive:

```bash
flutter create --platforms=android nour
```

Copy the supplied `lib/main.dart` and `pubspec.yaml` into the generated `nour/` folder, replacing the generated files.

Then:

```bash
cd nour
flutter pub get
flutter run
```

Connect an Android phone with USB debugging enabled, or start an Android emulator.

## Build an APK
For a debug APK for personal testing:

```bash
flutter build apk --debug
```

The APK will be created at:

`build/app/outputs/flutter-apk/app-debug.apk`

For a release APK, configure Android signing first. Do not publish an unsigned/debug APK to Google Play.

## Notes
- App display name can be changed in `android/app/src/main/AndroidManifest.xml` after project generation.
- Package/application ID should be set before publishing, for example `com.yourname.nour`.
- Test on multiple Android versions and screen sizes before release.
