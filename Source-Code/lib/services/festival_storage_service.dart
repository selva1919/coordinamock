import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/festival_models.dart';
import 'festival_seed_data.dart';

class FestivalStorageService {
  FestivalStorageService(this._prefs);

  final SharedPreferences? _prefs;

  List<FestivalPlan> loadPlans() {
    final raw = _prefs?.getString(AppConstants.plansStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.plans();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalPlan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePlans(List<FestivalPlan> plans) async {
    await _prefs?.setString(
      AppConstants.plansStorageKey,
      jsonEncode(plans.map((e) => e.toJson()).toList()),
    );
  }

  List<FestivalNeed> loadNeeds() {
    final raw = _prefs?.getString(AppConstants.needsStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.needs();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalNeed.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveNeeds(List<FestivalNeed> needs) async {
    await _prefs?.setString(
      AppConstants.needsStorageKey,
      jsonEncode(needs.map((e) => e.toJson()).toList()),
    );
  }

  List<JournalEntry> loadJournalEntries() {
    final raw = _prefs?.getString(AppConstants.journalStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.journalEntries();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveJournalEntries(List<JournalEntry> entries) async {
    await _prefs?.setString(
      AppConstants.journalStorageKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  List<FestivalEvent> loadEvents() {
    final raw = _prefs?.getString(AppConstants.eventsStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.events();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveEvents(List<FestivalEvent> events) async {
    await _prefs?.setString(
      AppConstants.eventsStorageKey,
      jsonEncode(events.map((e) => e.toJson()).toList()),
    );
  }

  List<FestivalTask> loadTasks() {
    final raw = _prefs?.getString(AppConstants.tasksStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.tasks();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<FestivalTask> tasks) async {
    await _prefs?.setString(
      AppConstants.tasksStorageKey,
      jsonEncode(tasks.map((e) => e.toJson()).toList()),
    );
  }

  List<VolunteerMember> loadVolunteers() {
    final raw = _prefs?.getString(AppConstants.volunteersStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.volunteers();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => VolunteerMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveVolunteers(List<VolunteerMember> volunteers) async {
    await _prefs?.setString(
      AppConstants.volunteersStorageKey,
      jsonEncode(volunteers.map((e) => e.toJson()).toList()),
    );
  }

  List<FestivalAnnouncement> loadAnnouncements() {
    final raw = _prefs?.getString(AppConstants.announcementsStorageKey);
    if (raw == null || raw.isEmpty) return FestivalSeedData.announcements();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalAnnouncement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAnnouncements(
    List<FestivalAnnouncement> announcements,
  ) async {
    await _prefs?.setString(
      AppConstants.announcementsStorageKey,
      jsonEncode(announcements.map((e) => e.toJson()).toList()),
    );
  }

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
}
