# TALENTA

> **Application ID:** `254`  
> **Chest No:** `254`  
> **Platform:** Android & Web (Flutter)  
> **Latest Release:** `v1.0.0` — `apk/talenta.apk`  
> **Status:** `Completed`

---

## Description

Handling skill sharing through scattered calls or messages can cause delays and confusion.the project organizes requests and updates related to skill sharing so community members can respond more efficiently

---

## Outcome

community members can post and discover skill sharing opportunities,connect with relevant participants and follow the status of each request

---

## End Users

- **Skill Learners:** Community members and students looking to learn new skills, request help, choose a preferred learning method, and track request progress.
- **Peer Mentors & Contributors:** Members offering their expertise across Technology, Art, Music, Languages, Fitness, and Business.
- **Campus & Local Communities:** Groups coordinating peer-to-peer learning sessions without relying on scattered phone calls or chat messages.

---

## Application Features

- **Login & Sign Up (Demo Auth):** Blue-purple Material 3 authentication screen with Email, Password, Show/Hide Password toggle, validation, and one-tap **Use Demo Account** login.
- **5-Tab Bottom Navigation:** Smooth navigation across **Home**, **Explore**, **Create**, **Request**, and **Profile**.
- **Home & 2×2 Dashboard:** Personalized welcome header, quick-access **Notifications**, **Saved Skills**, and **Messages** buttons, live search bar, 6 skill category chips, **Featured Skill** spotlight, and a 2×2 **Dashboard** (**Skills Offered**, **Skills Learning**, **Active Requests**, **Completed Exchanges**).
- **Explore Page (Grid / List, Filters & Sorting):** Toggle between responsive Grid and List views, filter by category (**Technology**, **Art**, **Music**, **Languages**, **Fitness**, **Business**), search by skill name/category/mentor, and sort by **Newest**, **Highest Rated**, **Name (A–Z)**, or **Urgency**.
- **Skill Cards & Skill Details:** Cards show image placeholder, skill name, mentor name, category, star rating, and favorite heart button. **Skill Details** displays full description, mentor profile, rating, learning options, and a **Request to Learn** form (message + preferred learning method).
- **Offer & Request Forms:** Dedicated **Create** tab to offer your own skills (Title, Category, Description) and a **Request Skill** modal to post learning requests.
- **Sent & Received Request Tracking:** Filter by **Sent** or **Received** and manage **Pending**, **Accepted**, **Rejected**, and **Completed** statuses.
- **Local Demo Chat, Saved Skills & Notifications:** 1-on-1 learner-mentor chat (`ChatListScreen` / `ChatScreen`), **Saved Skills** page, and **Notifications** screen for requests, acceptances, and completed exchanges.
- **Editable Profile & Offline Persistence:** Profile page with photo placeholder, name, bio, skills offered, skills learning, and `EditProfileSheet`. All profiles, favorites, offers, requests, and chats persist locally via `SharedPreferences`.

---

## Technical Flow

```text
main.dart (TalentaApp)
  └─► TalentaProvider (ChangeNotifier) ◄──► StorageService (SharedPreferences)
        │
        ├─► [Unauthenticated] AuthScreen (Login / Sign Up / Demo Auth)
        │
        └─► [Authenticated] 5-Tab NavigationBar Shell
              ├── 1. HomeScreen ──► Dashboard, Search, Categories, Featured Skill
              │     ├──► NotificationsScreen (Requests, Acceptances, Completed)
              │     ├──► SavedSkillsScreen (Favorited Skill Cards)
              │     └──► ChatListScreen ──► ChatScreen (Local Demo Messages)
              ├── 2. ExploreScreen (Grid/List, Category Filters, Sort)
              ├── 3. CreateScreen (Offer Skill / Request Skill Form)
              ├── 4. RequestsScreen (Sent/Received + Pending/Accepted/Rejected/Completed)
              └── 5. ProfileScreen (Photo, Bio, Skills Offered/Learning, EditProfileSheet)
                    │
                    └──► Tapping any Skill Card ──► SkillDetailsScreen ──► RequestLearnSheet
```

1. **Startup & Persistence:** `TalentaProvider.initialize()` loads saved auth session, profile details, skill requests/offers, favorite IDs, chat threads, and theme mode from `SharedPreferences` (seeding realistic demo data on first launch).
2. **Authentication Routing:** `TalentaApp` listens to `TalentaProvider.isAuthenticated` and routes to `AuthScreen` when signed out or the 5-tab `NavigationBar` shell when signed in.
3. **Reactive State Updates:** Creating offers/requests, toggling favorites, accepting/rejecting/completing requests, sending chat messages, or editing the profile immediately updates `TalentaProvider`, notifies all listening screens, and persists changes locally.

---

## App Requirements

- **Runtime & Platform:** Flutter SDK (`3.x`+), Dart SDK (`^3.14.3`), Android (API level per `flutter.minSdkVersion`), and Web.
- **Packages:** `material_ui` (Material 3 UI components) and `shared_preferences` (offline local storage).
- **Design & UX:** Material 3 blue-and-purple theme (`AppTheme.light` / `AppTheme.dark`), responsive layouts, clean typography, and `24px` rounded cards.
- **Offline-First:** No Firebase or external backend required; all user data remains stored locally across app restarts.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3 (`ThemeData`, light/dark themes, responsive layout) |
| **State Management** | `ChangeNotifier` (`TalentaProvider`) |
| **Local Storage / DB** | `SharedPreferences` (offline-first local persistence) |
| **Media & Device APIs** | Material 3 Icons, responsive layouts |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Key Features

- **Modern Auth & Theme:** Blue-purple Material 3 Login & Sign Up screen with password visibility toggle and one-tap demo authentication.
- **Home Dashboard & Discovery:** Personalized welcome header, live search across skill names/categories/mentors, 2×2 Dashboard metrics, and Featured Skill spotlight.
- **Explore Grid & List:** Browse all available skills in a responsive Grid or List view with category filters and sorting (**Newest**, **Highest Rated**, **Name A–Z**, **Urgency**).
- **Offer & Request Forms:** Dedicated forms to offer your own skills or request a skill to learn, plus a **Request to Learn** form with preferred learning method.
- **Sent & Received Tracking:** Filter requests by **Sent** or **Received** and manage **Pending**, **Accepted**, **Rejected**, and **Completed** statuses.
- **Chat, Favorites & Notifications:** Local demo learner-mentor chat, favorite skill saving, Notifications feed, and editable user Profile.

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
- **APK File:** [`apk/`](apk/) → `apk/talenta.apk`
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
Copy the generated APK from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` into `apk/talenta.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | `PASS (0 issues)` |
| Unit & Widget Tests | `flutter test` | `PASS (4/4 tests passed)` |
| Release Build | `flutter build apk --release` | `PASS (48.8 MB -> apk/talenta.apk)` |

---

## Limitations & Future Scope

- **Current Limitations:** Uses local demo data and `SharedPreferences` persistence; no live cloud backend or push notifications yet.
- **Future Enhancements:** Cloud sync, real-time messaging backend, push notifications, and user-uploaded profile photos.

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
