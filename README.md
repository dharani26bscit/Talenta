# <TALENTA>

> **Chest No:** `254`  
> **Platform:** Android (Flutter)  
> **Latest Release:** `v1.0.0` — `apk/TALENTA.apk`  
> **Status:** `Completed`

---

## Description

Handling skill sharing through scattered calls or messages can cause delays and confusion.the project organizes requests and updates related to skill sharing so community members can respond more efficiently

---

## Outcome

community members can post and discover skill sharing opportunities,connect with relevant participants and follow the status of each request

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3 (`ThemeData`, light/dark themes, responsive layout) |
| **State Management** | `<e.g., Provider / Riverpod / ChangeNotifier>` |
| **Local Storage / DB** | `<e.g., SQLite (sqflite) / SharedPreferences / Hive>` |
| **Media & Device APIs** | `<e.g., image_picker, path_provider, notifications, location>` |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Key Features

- **<Feature 1 Name>:** `<1–2 line explanation of what it does and why it matters.>`
- **<Feature 2 Name>:** `<1–2 line explanation.>`
- **<Feature 3 Name>:** `<1–2 line explanation.>`
- **<Feature 4 Name>:** `<1–2 line explanation.>`
- **<Feature 5 Name>:** `<1–2 line explanation.>`
- **<Feature 6 Name>:** `<1–2 line explanation.>`

---

## Screenshots

<!-- Replace or add screenshots saved inside assets/screenshots/ -->

| App Shell | `<Screen 2>` | `<Screen 3>` |
| :---: | :---: | :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) | `<!-- assets/screenshots/02-...png -->` | `<!-- assets/screenshots/03-...png -->` |

---

## App Icon (Optional)

To set a custom Android app icon:
1. Upload a square PNG image to `assets/icon.png` (recommended `1024×1024`).
2. Run inside `Source-Code/`:
   ```bash
   flutter pub get
   dart run flutter_launcher_icons
   ```
3. Rebuild the app/APK.

> **No image?** Just leave it — if `assets/icon.png` isn't added, the default Flutter icon stays as-is and nothing breaks.

---

## Latest Release & APK

- **Version:** `v1.0.0`
- **Build Command:** `flutter build apk --release`
- **APK File:** [`apk/`](apk/) → `apk/<AppName>.apk`
- **Changelog Entry:** See the top section of [CHANGELOG.md](CHANGELOG.md) for the latest release notes and commit progression.

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                # Compiled release APK build output
├── assets/
│   └── screenshots/    # App screenshots embedded in README & documentation
├── .agents/            # Commit progression changelog builder skill
├── setup/              # Setup scripts (setup.ps1, setup.sh) & workflow instructions
├── CHANGELOG.md        # Two-commit progression log & release history
└── README.md           # Project overview & latest release documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio / Android SDK & JDK (for Android builds)
- Git

### Run Locally
```bash
# 1. Clone the repository
git clone <your-repo-url>
cd <repo-folder>

# 2. Install Flutter dependencies
cd Source-Code
flutter pub get

# 3. Run the app
flutter run
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
Copy the generated APK from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` into `apk/<AppName>.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | `<PASS / Notes>` |
| Unit & Widget Tests | `flutter test` | `<PASS / X tests passed>` |
| Release Build | `flutter build apk --release` | `<PASS / File size>` |
| Device / Emulator Test | `flutter run` | `<Device model & notes>` |

---

## Limitations & Future Scope

- **Current Limitations:** `<e.g., Local demo data only; no live cloud backend or push notifications yet.>`
- **Future Enhancements:** `<e.g., Cloud sync, authentication, real-time notifications, analytics.>`

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
