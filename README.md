# Talenta

A Flutter Android starter application structured with **feature-first Clean Architecture**, **Material 3** (light & dark themes), and built-in **`ChangeNotifier` / `ValueNotifier`** state management with zero extra runtime dependencies.

## Project Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart                 # Root MaterialApp and ThemeMode binding
│   ├── app_dependencies.dart    # Composition root (DI container)
│   ├── app_shell.dart           # Smooth 4-tab NavigationBar (Home, Explorer, Requests, Profile)
│   └── theme/                   # Material 3 colors, spacing tokens, ThemeData
├── core/
│   ├── constants/               # Centralized strings
│   ├── data/                    # Shared local DemoData (no Firebase)
│   ├── errors/                  # AppException base class
│   ├── models/                  # Shared DemoUser, SkillCategory, SkillItem models
│   ├── state/                   # Shared ViewStatus enum
│   ├── theme/                   # ThemeController (ChangeNotifier)
│   └── widgets/                 # Reusable UI components
└── features/
    ├── home/                    # domain / data / presentation
    ├── explore/                 # domain / data / presentation
    ├── requests/                # domain / data / presentation
    └── profile/                 # domain / data / presentation
```

## Getting Started

```powershell
cd talenta
flutter pub get
flutter run
```

## Checks

```powershell
flutter analyze
flutter test
```
