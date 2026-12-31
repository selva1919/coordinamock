# Coordina — Neighbourhood Festival Coordinator

> **App Number:** `281`  
> **App Name:** `Coordina`  
> **Platform:** Android & Web (Flutter)  
> **Status:** Complete Prototype (Offline-first)

---

## App Description

**Coordina** is a modern, offline-first Flutter mobile application designed for neighbourhood committees, volunteer leads, and local organisers to plan and coordinate community festivals from a single workspace.

Everything works locally on the device using `SharedPreferences`, so schedules, festival plans, budgets, requirements, volunteer rosters, decisions, and announcements remain available even without an internet connection.

---

## End Users

- **Neighbourhood Festival Organisers / Committees:** Create and manage multiple festival plans, budgets, schedules, and readiness metrics.
- **Volunteer Team Leads:** Track volunteer assignments, shifts, zones, contact details, and live check-in status.
- **Logistics & Supplies Coordinators:** Record festival requirements, quantities, unit/total costs, and fulfillment status (`Needed → Ordered → Ready`).
- **Local Residents & Participants:** View event timings, venues with Google Maps navigation links, RSVP counts, and pinned neighbourhood notices.
- **Decision Makers & Treasurers:** Log festival decisions/progress in the journal and compare two festival plans side by side across budgets, guest counts, needs cost, and readiness.

---

## Technical Flows

```mermaid
flowchart TD
    A["Splash Screen (CoordinaLogo)"] --> B["Gmail Login Screen"]
    B -->|"Validated @gmail.com + password"| C["Home Overview Shell (5 Tabs)"]
    C --> D["Readiness Dashboard"]
    C --> E["Festival Plans (CRUD + Set Active)"]
    E --> F["Add / Edit Festival Form"]
    E --> G["Festival Comparison (Plan A vs Plan B)"]
    C --> H["Needs Management (Status & Cost Tracking)"]
    C --> I["Festival Journal (Decisions / Notes / Progress)"]
    C --> J["Global Search (Plans, People, Needs, Journal)"]
    C --> K["Bottom Tabs: Schedule • Tasks • Team • Updates"]
    K --> L["SharedPreferences Local Storage"]
    E --> L
    H --> L
    I --> L
```

1. **Startup & Authentication Flow:** `main.dart` initializes `SharedPreferences` and loads `FestivalStorageService` → `CoordinaApp` shows `SplashScreen` → transitions to `LoginScreen` → validates Gmail format and password → persists email locally → opens the 5-tab `NavigationBar` shell.
2. **State & Persistence Flow:** All UI screens interact with `FestivalController` (`ChangeNotifier`) → mutations immediately update in-memory state, notify `ListenableBuilder` listeners, and serialize JSON lists to `SharedPreferences` (with safe fallback to `FestivalSeedData` if storage is empty or corrupted).
3. **CRUD, Confirmation & Undo Flow:** Create/Edit forms validate input via `AppFeedback` → Delete actions trigger `showDeleteConfirmDialog` → confirmed deletion removes the item and displays `showUndoDeleteSnackBar` → tapping **Undo** restores the record and re-saves it locally.
4. **Search, Filter & Comparison Flow:** Global Search filters across plans, volunteers, needs, and journal entries with direct navigation. Management screens apply live filter chips and sort comparators. `FestivalComparisonScreen` parses budgets, compares guest counts, estimates needs cost, computes readiness scores, and highlights deltas and leaders.

---

## Key Features

- **Responsive Splash Screen & Custom Logo:** Vector `CustomPainter` emblem (`CoordinaLogo`) with smooth scale/fade entrance and tap-to-skip transition.
- **Gmail Login Screen:** Material 3 sign-in and create-account toggle validating `@gmail.com` addresses and minimum 6-character passwords, persisting the active coordinator session locally.
- **Home Overview & Google Maps Venue Card:** Active festival hero banner with readiness progress bar, KPI summary grid, quick actions, interactive venue map with 5 festival pins and copyable Google Maps navigation links, pinned notice, upcoming events, and open task quick-toggle.
- **Readiness Dashboard:** Circular readiness gauge weighted across tasks (60%), volunteer check-ins (25%), and active plans (15%), plus category breakdown bars.
- **Multiple Festival Plans:** Create, view, search, filter (`All` / `Active` / `Upcoming`), sort (`Default` / `Name` / `Guests`), set active, edit, and delete multiple festival plans with date picker and budget support.
- **Schedule Management:** Add events with category filter chips, sort by title or RSVPs, increment RSVPs, delete with confirmation and Undo.
- **Coordination Tasks:** Track readiness progress, filter (`All` / `Open` / `Done`), sort (`Default` / `Priority` / `Title`), toggle completion, and delete with confirmation and Undo.
- **Volunteer / Team Management:** Search by name/role/zone, filter by check-in status, sort by name or zone, toggle check-in, edit, and delete with confirmation and Undo.
- **Needs Management:** Record festival requirements with quantity, unit cost, computed total cost, status cycling (`Needed → Ordered → Ready`), filtering, sorting, edit, and delete with confirmation and Undo.
- **Festival Journal:** Log decisions, notes, and progress updates with search, type filters, sorting, edit, and delete with confirmation and Undo.
- **Announcements / Updates:** Publish neighbourhood updates, pin important notices to the top, filter (`All` / `Pinned` / `Standard`), sort, and delete with confirmation and Undo.
- **Global Search:** Search across festival plans, people, needs, and journal entries from a single screen with scope chips and direct navigation.
- **Festival Comparison:** Compare any two festival plans side by side across budget, expected guests, estimated needs cost, and readiness score, with a Key Differences summary card, delta badges, and leader indicators.
- **Undo Delete & Validation:** Confirmation dialogs before deleting records, floating Undo snackbars on delete, and consistent Material 3 error/success feedback across all forms.
- **Light & Dark Mode:** Material 3 theming (`system` / `light` / `dark` toggle) with consistent rounded cards, sheets, dialogs, and typography.

---

## Technologies Used

| Category | Technology / Package |
|---|---|
| **Framework & Language** | Flutter `3.50.3`, Dart `3.14.3` |
| **UI & Design** | Material 3 (`material_ui: ^1.14.0`), custom `ColorScheme`, light & dark themes |
| **State Management** | `ChangeNotifier` (`FestivalController`) + `ListenableBuilder` |
| **Local Storage** | `shared_preferences: ^2.5.3` (offline JSON persistence with safe fallback) |
| **Testing & Quality** | `flutter_test`, `flutter_lints: ^6.0.0`, `flutter analyze` |
| **Version Control** | Git & GitHub |

---

## Project Structure

```text
.
├── Source-Code/
│   ├── lib/
│   │   ├── core/          # App constants, storage keys, categories, zones
│   │   ├── models/        # Data models (plan, event, task, need, volunteer, journal, announcement)
│   │   ├── providers/     # FestivalController state management
│   │   ├── routes/        # Typed AppTab navigation enum
│   │   ├── screens/       # 13 Coordina feature screens
│   │   ├── services/      # FestivalStorageService & FestivalSeedData
│   │   ├── theme/         # Material 3 light & dark AppTheme
│   │   ├── utils/         # AppFeedback validation & snackbar helpers
│   │   ├── widgets/       # Reusable logo, map card, stat card, dialogs, snackbars
│   │   ├── app.dart       # App root & 5-tab NavigationBar shell
│   │   └── main.dart      # Entry point initializing SharedPreferences
│   └── test/              # Unit, persistence, and widget test suites (18 tests)
├── apk/                   # Release APK output folder
├── assets/screenshots/    # App screenshots
├── setup/                 # Template setup scripts & workflow docs
└── README.md              # Project documentation
```

---

## Installation Steps

### Prerequisites
- Flutter SDK (`3.50.x` or later stable)
- Android Studio / Android SDK & JDK 17 (for building/running on Android)
- Git

### Setup
```bash
# 1. Clone the repository
git clone https://github.com/selva1919/coordinamock.git
cd coordinamock

# 2. Navigate to the Flutter project
cd Source-Code

# 3. Install dependencies
flutter pub get

# 4. Run static analysis & tests
flutter analyze
flutter test

# 5. Run the app on an Android device/emulator
flutter run
```

To build a release Android APK:
```bash
cd Source-Code
flutter build apk --release
```
The compiled APK is generated at `Source-Code/build/app/outputs/flutter-apk/app-release.apk`.

---

## Usage Instructions

1. **Launch & Sign In:** Wait for the Coordina splash screen (or tap to skip), then sign in using any valid `@gmail.com` address and a password of at least 6 characters.
2. **Explore Home:** Review the active festival readiness banner, KPI cards, quick actions, and interactive Google Maps venue card (tap a pin and press **Navigate** to copy its Google Maps link).
3. **Manage Plans & Details:** Open **Festival plans** from the Home hero banner to add/edit plans, switch the active festival, or tap the compare icon to evaluate two plans side by side.
4. **Track Needs & Journal:** Open **Needs** to record supplies, quantities, unit/total costs, and fulfillment status, and **Journal** to log key decisions, notes, and progress updates.
5. **Coordinate Daily Operations:** Use the bottom navigation tabs (**Schedule**, **Tasks**, **Team**, **Updates**) to filter, sort, add, edit, check in volunteers, RSVP to events, and delete safely with confirmation dialogs and **Undo**.
6. **Search Everything:** Tap the **Search** icon on the Home screen to find matching plans, people, needs, or journal entries instantly.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze --no-pub` | **No issues found** |
| Unit & Widget Tests | `flutter test --no-pub` | **18 / 18 passed** |
