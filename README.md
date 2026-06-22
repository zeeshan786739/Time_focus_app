# FocusFlow

Premium focus timer and productivity app built with Flutter.

## Performance testing

Debug builds are slower than production. Use these commands to measure real-world performance:

```bash
flutter run --profile
flutter build apk --release
flutter build appbundle --release
```

Profile and release modes use AOT compilation and omit debug overhead, so scrolling, taps, and timers feel closer to what users experience on device.

## Native splash

FocusFlow uses a single native splash screen (no in-app duplicate). Branding is generated from `assets/icons/focusflow_splash.png` and shown while tasks/theme load. After initialization, the app goes directly to the home screen.

After changing splash assets in `pubspec.yaml`:

```bash
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Features

- Focus timers with start, pause, reset, complete, and delete
- Local persistence for active and completed tasks
- Alarm and local notifications on session complete
- Light and dark themes
- Stats: focus hours, daily completions, running sessions, streak
