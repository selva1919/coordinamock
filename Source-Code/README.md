# Coordina — Neighbourhood Festival Coordinator

- **App Number:** `281`
- **App Name:** `Coordina`

## App Description

**Coordina** is an offline-first Flutter Android mobile application for coordinating neighbourhood festivals. It lets committees manage multiple festival plans, schedules, tasks, volunteers, requirements/costs, journal decisions, announcements, global search, and side-by-side plan comparisons—all persisted locally via `SharedPreferences`.

## End Users

- **Festival Organisers & Committees:** Plan events, budgets, dates, and track overall readiness.
- **Volunteer Leads:** Manage team roles, shifts, zones, and live check-ins.
- **Logistics Coordinators:** Track requirements, quantities, costs, and fulfillment status.
- **Neighbourhood Residents & Treasurers:** Browse event venues/maps, RSVP, read pinned notices, and compare festival plans.

## Technical Flows

1. **Launch & Auth:** `main.dart` loads `SharedPreferences` → `SplashScreen` → `LoginScreen` (`@gmail.com` + password validation) → 5-tab `NavigationBar` shell.
2. **State & Storage:** Screens read/write through `FestivalController` (`ChangeNotifier`), which notifies listeners and persists JSON records to `SharedPreferences` with safe fallback to `FestivalSeedData`.
3. **CRUD & Safety:** Forms validate via `AppFeedback`; deletes ask via `showDeleteConfirmDialog` and show `showUndoDeleteSnackBar` to restore removed records.
4. **Search, Filter & Compare:** Live search across plans, people, needs, and journal entries; filter chips and sort menus on all management screens; side-by-side `FestivalComparisonScreen` highlighting deltas and leaders.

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
