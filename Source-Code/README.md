# Coordina — Neighbourhood Festival Coordinator

An offline-first Flutter Android mobile application for coordinating neighbourhood festivals.

## Architecture

- `lib/core/` — App constants, storage keys, categories, and festival zones
- `lib/routes/` — Typed bottom navigation tab definitions
- `lib/models/` — `FestivalPlan`, `FestivalEvent`, `FestivalTask`, `FestivalNeed`, `VolunteerMember`, `JournalEntry`, `FestivalAnnouncement`
- `lib/services/` — `FestivalStorageService` (`SharedPreferences`) and `FestivalSeedData`
- `lib/providers/` — `FestivalController` (`ChangeNotifier`) state management
- `lib/theme/` — Material 3 light & dark themes
- `lib/utils/` — `AppFeedback` validation & snackbar helpers
- `lib/widgets/` — `CoordinaLogo`, `FestivalMapCard`, `StatCard`, `SectionHeader`, `EmptyState`, delete confirmation dialog, and undo snackbar
- `lib/screens/` — Splash, Gmail Login, Home Overview, Readiness Dashboard, Festival Plans, Add/Edit Festival Form, Schedule, Tasks, Volunteers/Team, Needs Management, Festival Journal, Announcements, Global Search, and Festival Comparison

## Verification

- `flutter analyze --no-pub`: **0 issues found**
- `flutter test --no-pub`: **18 / 18 passed**
  - `test/app_flows_test.dart` (5 tests)
  - `test/storage_persistence_test.dart` (2 tests)
  - `test/widget_test.dart` (11 tests)
