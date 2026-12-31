import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/festival_models.dart';
import 'festival_seed_data.dart';

class FestivalStorageService {
  FestivalStorageService(this._prefs);

  final SharedPreferences? _prefs;

  List<T> _loadList<T>({
    required String key,
    required T Function(Map<String, dynamic>) fromJson,
    required List<T> Function() fallback,
  }) {
    final raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return fallback();
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return fallback();
    } on TypeError {
      return fallback();
    }
  }

  Future<void> _saveList<T>({
    required String key,
    required List<T> items,
    required Map<String, dynamic> Function(T) toJson,
  }) async {
    await _prefs?.setString(
      key,
      jsonEncode(items.map(toJson).toList()),
    );
  }

  List<FestivalPlan> loadPlans() => _loadList(
        key: AppConstants.plansStorageKey,
        fromJson: FestivalPlan.fromJson,
        fallback: FestivalSeedData.plans,
      );

  Future<void> savePlans(List<FestivalPlan> plans) => _saveList(
        key: AppConstants.plansStorageKey,
        items: plans,
        toJson: (item) => item.toJson(),
      );

  List<FestivalNeed> loadNeeds() => _loadList(
        key: AppConstants.needsStorageKey,
        fromJson: FestivalNeed.fromJson,
        fallback: FestivalSeedData.needs,
      );

  Future<void> saveNeeds(List<FestivalNeed> needs) => _saveList(
        key: AppConstants.needsStorageKey,
        items: needs,
        toJson: (item) => item.toJson(),
      );

  List<JournalEntry> loadJournalEntries() => _loadList(
        key: AppConstants.journalStorageKey,
        fromJson: JournalEntry.fromJson,
        fallback: FestivalSeedData.journalEntries,
      );

  Future<void> saveJournalEntries(List<JournalEntry> entries) => _saveList(
        key: AppConstants.journalStorageKey,
        items: entries,
        toJson: (item) => item.toJson(),
      );

  List<FestivalEvent> loadEvents() => _loadList(
        key: AppConstants.eventsStorageKey,
        fromJson: FestivalEvent.fromJson,
        fallback: FestivalSeedData.events,
      );

  Future<void> saveEvents(List<FestivalEvent> events) => _saveList(
        key: AppConstants.eventsStorageKey,
        items: events,
        toJson: (item) => item.toJson(),
      );

  List<FestivalTask> loadTasks() => _loadList(
        key: AppConstants.tasksStorageKey,
        fromJson: FestivalTask.fromJson,
        fallback: FestivalSeedData.tasks,
      );

  Future<void> saveTasks(List<FestivalTask> tasks) => _saveList(
        key: AppConstants.tasksStorageKey,
        items: tasks,
        toJson: (item) => item.toJson(),
      );

  List<VolunteerMember> loadVolunteers() => _loadList(
        key: AppConstants.volunteersStorageKey,
        fromJson: VolunteerMember.fromJson,
        fallback: FestivalSeedData.volunteers,
      );

  Future<void> saveVolunteers(List<VolunteerMember> volunteers) => _saveList(
        key: AppConstants.volunteersStorageKey,
        items: volunteers,
        toJson: (item) => item.toJson(),
      );

  List<FestivalAnnouncement> loadAnnouncements() => _loadList(
        key: AppConstants.announcementsStorageKey,
        fromJson: FestivalAnnouncement.fromJson,
        fallback: FestivalSeedData.announcements,
      );

  Future<void> saveAnnouncements(List<FestivalAnnouncement> announcements) =>
      _saveList(
        key: AppConstants.announcementsStorageKey,
        items: announcements,
        toJson: (item) => item.toJson(),
      );

  String loadThemeMode() =>
      _prefs?.getString(AppConstants.themeModeStorageKey) ?? 'system';

  Future<void> saveThemeMode(String mode) async {
    await _prefs?.setString(AppConstants.themeModeStorageKey, mode);
  }

  String? loadUserEmail() => _prefs?.getString(AppConstants.userEmailStorageKey);

  Future<void> saveUserEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _prefs?.remove(AppConstants.userEmailStorageKey);
    } else {
      await _prefs?.setString(AppConstants.userEmailStorageKey, email);
    }
  }

  Future<void> clearAllData() async {
    await _prefs?.remove(AppConstants.plansStorageKey);
    await _prefs?.remove(AppConstants.needsStorageKey);
    await _prefs?.remove(AppConstants.journalStorageKey);
    await _prefs?.remove(AppConstants.eventsStorageKey);
    await _prefs?.remove(AppConstants.tasksStorageKey);
    await _prefs?.remove(AppConstants.volunteersStorageKey);
    await _prefs?.remove(AppConstants.announcementsStorageKey);
    await _prefs?.remove(AppConstants.themeModeStorageKey);
    await _prefs?.remove(AppConstants.userEmailStorageKey);
  }
}
