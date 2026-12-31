import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/festival_models.dart';

class FestivalStorageService {
  FestivalStorageService(this._prefs);

  final SharedPreferences? _prefs;

  static const _eventsKey = 'coordina_events_v1';
  static const _tasksKey = 'coordina_tasks_v1';
  static const _volunteersKey = 'coordina_volunteers_v1';
  static const _announcementsKey = 'coordina_announcements_v1';
  static const _themeModeKey = 'coordina_theme_mode_v1';

  List<FestivalEvent> loadEvents() {
    final raw = _prefs?.getString(_eventsKey);
    if (raw == null || raw.isEmpty) return _seedEvents();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveEvents(List<FestivalEvent> events) async {
    await _prefs?.setString(
      _eventsKey,
      jsonEncode(events.map((e) => e.toJson()).toList()),
    );
  }

  List<FestivalTask> loadTasks() {
    final raw = _prefs?.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return _seedTasks();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<FestivalTask> tasks) async {
    await _prefs?.setString(
      _tasksKey,
      jsonEncode(tasks.map((e) => e.toJson()).toList()),
    );
  }

  List<VolunteerMember> loadVolunteers() {
    final raw = _prefs?.getString(_volunteersKey);
    if (raw == null || raw.isEmpty) return _seedVolunteers();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => VolunteerMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveVolunteers(List<VolunteerMember> volunteers) async {
    await _prefs?.setString(
      _volunteersKey,
      jsonEncode(volunteers.map((e) => e.toJson()).toList()),
    );
  }

  List<FestivalAnnouncement> loadAnnouncements() {
    final raw = _prefs?.getString(_announcementsKey);
    if (raw == null || raw.isEmpty) return _seedAnnouncements();
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => FestivalAnnouncement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAnnouncements(
      List<FestivalAnnouncement> announcements) async {
    await _prefs?.setString(
      _announcementsKey,
      jsonEncode(announcements.map((e) => e.toJson()).toList()),
    );
  }

  String loadThemeMode() => _prefs?.getString(_themeModeKey) ?? 'system';

  Future<void> saveThemeMode(String mode) async {
    await _prefs?.setString(_themeModeKey, mode);
  }

  static List<FestivalEvent> _seedEvents() => const [
        FestivalEvent(
          id: 'evt-1',
          title: 'Opening Lantern Parade',
          dateLabel: 'Sat, Jan 16',
          timeSlot: '5:30 PM – 6:30 PM',
          venue: 'Maple Street Square',
          coordinator: 'Meera Nair',
          category: 'Cultural',
          notes: 'Gather near the north fountain with paper lanterns.',
          rsvpCount: 64,
        ),
        FestivalEvent(
          id: 'evt-2',
          title: 'Community Food Fair',
          dateLabel: 'Sat, Jan 16',
          timeSlot: '6:30 PM – 9:00 PM',
          venue: 'East Lawn Pavilion',
          coordinator: 'Arjun Rao',
          category: 'Food',
          notes: '12 home-chef stalls with vegetarian & allergy labels.',
          rsvpCount: 112,
        ),
        FestivalEvent(
          id: 'evt-3',
          title: 'Acoustic Folk & Kids Stage',
          dateLabel: 'Sun, Jan 17',
          timeSlot: '4:00 PM – 6:00 PM',
          venue: 'Bandstand Stage',
          coordinator: 'Priya Menon',
          category: 'Music',
          notes: 'Soundcheck starts at 3:15 PM; bring extra chairs.',
          rsvpCount: 78,
        ),
        FestivalEvent(
          id: 'evt-4',
          title: 'Craft & Rangoli Workshop',
          dateLabel: 'Sun, Jan 17',
          timeSlot: '10:00 AM – 12:00 PM',
          venue: 'Community Hall',
          coordinator: 'David Thomas',
          category: 'Workshop',
          notes: 'Supplies provided for up to 40 neighbourhood families.',
          rsvpCount: 39,
        ),
      ];

  static List<FestivalTask> _seedTasks() => const [
        FestivalTask(
          id: 'tsk-1',
          title: 'Confirm generator backup for bandstand',
          category: 'Power',
          assignee: 'Vikram S.',
          dueLabel: 'Fri 6 PM',
          priority: TaskPriority.high,
        ),
        FestivalTask(
          id: 'tsk-2',
          title: 'Hang festoon lights across Maple Street',
          category: 'Decor',
          assignee: 'Decor Team',
          dueLabel: 'Sat 11 AM',
          priority: TaskPriority.high,
          isCompleted: true,
        ),
        FestivalTask(
          id: 'tsk-3',
          title: 'Set up waste sorting & compost bins',
          category: 'Cleanup',
          assignee: 'Green Squad',
          dueLabel: 'Sat 3 PM',
          priority: TaskPriority.medium,
        ),
        FestivalTask(
          id: 'tsk-4',
          title: 'Print stall map & emergency contact cards',
          category: 'Signage',
          assignee: 'Ananya K.',
          dueLabel: 'Fri 2 PM',
          priority: TaskPriority.low,
          isCompleted: true,
        ),
        FestivalTask(
          id: 'tsk-5',
          title: 'Stock first-aid tent near main gate',
          category: 'Safety',
          assignee: 'Dr. Kavita',
          dueLabel: 'Sat 4 PM',
          priority: TaskPriority.high,
        ),
      ];

  static List<VolunteerMember> _seedVolunteers() => const [
        VolunteerMember(
          id: 'vol-1',
          name: 'Meera Nair',
          role: 'Stage Lead',
          shift: 'Sat 4–9 PM',
          zone: 'Bandstand',
          phone: '555-0142',
          isCheckedIn: true,
        ),
        VolunteerMember(
          id: 'vol-2',
          name: 'Arjun Rao',
          role: 'Food Zone Coordinator',
          shift: 'Sat 5–10 PM',
          zone: 'East Lawn',
          phone: '555-0188',
          isCheckedIn: true,
        ),
        VolunteerMember(
          id: 'vol-3',
          name: 'Priya Menon',
          role: 'Guest Welcome',
          shift: 'Sun 3–7 PM',
          zone: 'Main Gate',
          phone: '555-0164',
        ),
        VolunteerMember(
          id: 'vol-4',
          name: 'David Thomas',
          role: 'Logistics & Tables',
          shift: 'Sat 2–6 PM',
          zone: 'Community Hall',
          phone: '555-0197',
        ),
      ];

  static List<FestivalAnnouncement> _seedAnnouncements() => const [
        FestivalAnnouncement(
          id: 'ann-1',
          title: 'Road closure notice',
          message:
              'Maple Street between 2nd and 4th Ave will be pedestrian-only on Sat from 4:00 PM to 10:30 PM.',
          author: 'Festival Committee',
          timestampLabel: '2h ago',
          isPinned: true,
        ),
        FestivalAnnouncement(
          id: 'ann-2',
          title: 'Volunteer briefing at 4 PM',
          message:
              'All Saturday shift leads please meet at the Community Hall porch for badges and walkie-talkies.',
          author: 'Meera Nair',
          timestampLabel: '5h ago',
        ),
        FestivalAnnouncement(
          id: 'ann-3',
          title: 'Bring reusable bottles',
          message:
              'Free filtered water refill stations are available beside the Bandstand and East Lawn.',
          author: 'Green Squad',
          timestampLabel: '1d ago',
        ),
      ];
}
