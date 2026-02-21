# Repository Guidelines

## Project Structure & Module Organization
This is a Flutter app. Core Dart source lives in `lib/`, with entry point `lib/main.dart` and feature screens such as `lib/secondScreen.dart` and `lib/playersStats.dart`. Shared UI and helpers live in files like `lib/theme.dart` and `lib/function.dart`. Static assets are in `assets/` (icons, splash images), and platform shells are in `android/` and `ios/`. Generated build outputs go to `build/`.

## Build, Test, and Development Commands
Use Flutter CLI from the repo root.

```bash
flutter pub get   # install dependencies
flutter run       # run on a connected device or emulator
flutter test      # run tests (if/when added under test/)
```

If you add release builds, use the standard Flutter commands (for example, `flutter build apk` or `flutter build ios`) and document any extra flags here.

## Coding Style & Naming Conventions
Use standard Dart/Flutter conventions.

- Indentation: 2 spaces, no tabs.
- File names: `lower_snake_case.dart` (for example, `value_compare.dart`).
- Types/classes: `UpperCamelCase`.
- Variables/functions: `lowerCamelCase`.
- Prefer small widgets and helper functions in `lib/` files rather than huge single files.

Linting uses `flutter_lints` (see `pubspec.yaml`). If you add `analysis_options.yaml`, keep it in sync with team preferences.

## Testing Guidelines
There is no `test/` directory yet. When adding tests, place them under `test/` and follow Flutter’s `*_test.dart` naming pattern. Run tests with `flutter test`.

## Commit & Pull Request Guidelines
Recent commit history uses short, lowercase messages (for example, `app`, `assets`, `android`). Follow this minimal style unless the team agrees to a more descriptive convention.

PRs should include:

- A concise summary of changes.
- Notes on how to run or verify the update.
- Screenshots or screen recordings for UI changes.

## Configuration & Secrets
The app loads environment values via `flutter_dotenv`. Ensure a local `.env` exists when needed (it is listed under `flutter assets` in `pubspec.yaml`). Never commit secrets or API keys.
