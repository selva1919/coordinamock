import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../services/festival_storage_service.dart';

class FestivalController extends ChangeNotifier {
  FestivalController(this._storage) {
    _plans = _storage.loadPlans();
    _needs = _storage.loadNeeds();
    _journalEntries = _storage.loadJournalEntries();
    _events = _storage.loadEvents();
    _tasks = _storage.loadTasks();
    _volunteers = _storage.loadVolunteers();
    _announcements = _storage.loadAnnouncements();
    _themeMode = _parseThemeMode(_storage.loadThemeMode());
    _userEmail = _storage.loadUserEmail();
  }

  final FestivalStorageService _storage;

  late List<FestivalPlan> _plans;
  late List<FestivalNeed> _needs;
  late List<JournalEntry> _journalEntries;
  late List<FestivalEvent> _events;
  late List<FestivalTask> _tasks;
  late List<VolunteerMember> _volunteers;
  late List<FestivalAnnouncement> _announcements;
  late ThemeMode _themeMode;
  String? _userEmail;

  FestivalPlan get activePlan => _plans.firstWhere(
        (p) => p.isActive,
        orElse: () => _plans.first,
      );

  String get festivalName =>
      _plans.isEmpty ? 'Coordina Festival' : activePlan.name;
  String get festivalDates => _plans.isEmpty
      ? 'Plan dates TBD'
      : '${activePlan.dateRange} • ${activePlan.venue}';
  String? get userEmail => _userEmail;
  bool get isSignedIn => _userEmail != null && _userEmail!.isNotEmpty;

  List<FestivalPlan> get plans => List.unmodifiable(_plans);
  List<FestivalNeed> get needs => List.unmodifiable(_needs);
  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);
  List<FestivalEvent> get events => List.unmodifiable(_events);
  List<FestivalTask> get tasks => List.unmodifiable(_tasks);
  List<VolunteerMember> get volunteers => List.unmodifiable(_volunteers);
  List<FestivalAnnouncement> get announcements {
    final sorted = [..._announcements];
    sorted.sort((a, b) {
      if (a.isPinned == b.isPinned) return 0;
      return a.isPinned ? -1 : 1;
    });
    return List.unmodifiable(sorted);
  }

  ThemeMode get themeMode => _themeMode;

  int get completedTaskCount => _tasks.where((t) => t.isCompleted).length;
  int get readyNeedsCount =>
      _needs.where((n) => n.status == NeedStatus.ready).length;
  double get totalNeedsCost =>
      _needs.fold(0.0, (sum, need) => sum + need.totalCost);
  int get pendingTaskCount => _tasks.length - completedTaskCount;
  double get taskProgress =>
      _tasks.isEmpty ? 0 : completedTaskCount / _tasks.length;
  int get checkedInVolunteerCount =>
      _volunteers.where((v) => v.isCheckedIn).length;
  int get totalRsvps =>
      _events.fold(0, (sum, event) => sum + event.rsvpCount);

  double get volunteerCheckInRate => _volunteers.isEmpty
      ? 0
      : checkedInVolunteerCount / _volunteers.length;

  double get overallReadiness {
    final taskScore = taskProgress * 0.6;
    final volunteerScore = volunteerCheckInRate * 0.25;
    final planScore = (_events.isNotEmpty ? 1.0 : 0.0) * 0.15;
    return (taskScore + volunteerScore + planScore).clamp(0.0, 1.0);
  }

  void signIn(String email) {
    _userEmail = email.trim().toLowerCase();
    _storage.saveUserEmail(_userEmail);
    notifyListeners();
  }

  void signOut() {
    _userEmail = null;
    _storage.saveUserEmail(null);
    notifyListeners();
  }

  Future<void> resetAllLocalData() async {
    await _storage.clearAllData();
    _plans = _storage.loadPlans();
    _needs = _storage.loadNeeds();
    _journalEntries = _storage.loadJournalEntries();
    _events = _storage.loadEvents();
    _tasks = _storage.loadTasks();
    _volunteers = _storage.loadVolunteers();
    _announcements = _storage.loadAnnouncements();
    _themeMode = _parseThemeMode(_storage.loadThemeMode());
    _userEmail = _storage.loadUserEmail();
    notifyListeners();
  }

  String _nextId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  static ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void cycleThemeMode() {
    switch (_themeMode) {
      case ThemeMode.system:
        _themeMode = ThemeMode.light;
      case ThemeMode.light:
        _themeMode = ThemeMode.dark;
      case ThemeMode.dark:
        _themeMode = ThemeMode.system;
    }
    _storage.saveThemeMode(_themeMode.name);
    notifyListeners();
  }

  void addPlan({
    required String name,
    required String dateRange,
    required String venue,
    String budgetEstimate = '',
    int expectedGuests = 100,
    String description = '',
    bool setActive = false,
  }) {
    final newPlan = FestivalPlan(
      id: _nextId('pln'),
      name: name.trim(),
      dateRange: dateRange.trim(),
      venue: venue.trim(),
      budgetEstimate: budgetEstimate.trim(),
      expectedGuests: expectedGuests,
      description: description.trim(),
      isActive: setActive || _plans.isEmpty,
    );
    _plans = [
      newPlan,
      ..._plans.map(
        (p) => newPlan.isActive ? p.copyWith(isActive: false) : p,
      ),
    ];
    _storage.savePlans(_plans);
    notifyListeners();
  }

  void updatePlan(FestivalPlan updated) {
    _plans = _plans.map((p) {
      if (p.id == updated.id) return updated;
      return updated.isActive ? p.copyWith(isActive: false) : p;
    }).toList();
    if (_plans.isNotEmpty && !_plans.any((p) => p.isActive)) {
      _plans[0] = _plans[0].copyWith(isActive: true);
    }
    _storage.savePlans(_plans);
    notifyListeners();
  }

  void setActivePlan(String planId) {
    _plans = _plans
        .map((p) => p.copyWith(isActive: p.id == planId))
        .toList();
    _storage.savePlans(_plans);
    notifyListeners();
  }

  void deletePlan(String planId) {
    final remaining = _plans.where((p) => p.id != planId).toList();
    if (remaining.isNotEmpty && !remaining.any((p) => p.isActive)) {
      remaining[0] = remaining[0].copyWith(isActive: true);
    }
    _plans = remaining;
    _storage.savePlans(_plans);
    notifyListeners();
  }

  void restorePlan(FestivalPlan plan) {
    if (_plans.any((p) => p.id == plan.id)) return;
    _plans = [
      plan,
      ..._plans.map((p) => plan.isActive ? p.copyWith(isActive: false) : p),
    ];
    _storage.savePlans(_plans);
    notifyListeners();
  }

  void addNeed({
    required String name,
    required String category,
    required int quantity,
    required double unitCost,
    NeedStatus status = NeedStatus.needed,
    String notes = '',
  }) {
    _needs = [
      FestivalNeed(
        id: _nextId('ned'),
        name: name.trim(),
        category: category.trim(),
        quantity: quantity,
        unitCost: unitCost,
        status: status,
        notes: notes.trim(),
      ),
      ..._needs,
    ];
    _storage.saveNeeds(_needs);
    notifyListeners();
  }

  void updateNeed(FestivalNeed updated) {
    _needs = _needs.map((n) => n.id == updated.id ? updated : n).toList();
    _storage.saveNeeds(_needs);
    notifyListeners();
  }

  void cycleNeedStatus(String needId) {
    _needs = _needs
        .map((n) => n.id == needId ? n.copyWith(status: n.status.next) : n)
        .toList();
    _storage.saveNeeds(_needs);
    notifyListeners();
  }

  void deleteNeed(String needId) {
    _needs = _needs.where((n) => n.id != needId).toList();
    _storage.saveNeeds(_needs);
    notifyListeners();
  }

  void restoreNeed(FestivalNeed need) {
    if (_needs.any((n) => n.id == need.id)) return;
    _needs = [need, ..._needs];
    _storage.saveNeeds(_needs);
    notifyListeners();
  }

  void addJournalEntry({
    required String title,
    required String content,
    required String author,
    JournalEntryType type = JournalEntryType.note,
  }) {
    _journalEntries = [
      JournalEntry(
        id: _nextId('jrn'),
        title: title.trim(),
        content: content.trim(),
        author: author.trim(),
        dateLabel: 'Just now',
        type: type,
      ),
      ..._journalEntries,
    ];
    _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  void updateJournalEntry(JournalEntry updated) {
    _journalEntries = _journalEntries
        .map((entry) => entry.id == updated.id ? updated : entry)
        .toList();
    _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  void deleteJournalEntry(String entryId) {
    _journalEntries =
        _journalEntries.where((entry) => entry.id != entryId).toList();
    _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  void restoreJournalEntry(JournalEntry entry) {
    if (_journalEntries.any((e) => e.id == entry.id)) return;
    _journalEntries = [entry, ..._journalEntries];
    _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  void addEvent({
    required String title,
    required String dateLabel,
    required String timeSlot,
    required String venue,
    required String coordinator,
    required String category,
    String notes = '',
  }) {
    _events = [
      FestivalEvent(
        id: _nextId('evt'),
        title: title.trim(),
        dateLabel: dateLabel.trim(),
        timeSlot: timeSlot.trim(),
        venue: venue.trim(),
        coordinator: coordinator.trim(),
        category: category.trim(),
        notes: notes.trim(),
      ),
      ..._events,
    ];
    _storage.saveEvents(_events);
    notifyListeners();
  }

  void incrementRsvp(String eventId) {
    _events = _events
        .map((e) => e.id == eventId ? e.copyWith(rsvpCount: e.rsvpCount + 1) : e)
        .toList();
    _storage.saveEvents(_events);
    notifyListeners();
  }

  void deleteEvent(String eventId) {
    _events = _events.where((e) => e.id != eventId).toList();
    _storage.saveEvents(_events);
    notifyListeners();
  }

  void restoreEvent(FestivalEvent event) {
    if (_events.any((e) => e.id == event.id)) return;
    _events = [event, ..._events];
    _storage.saveEvents(_events);
    notifyListeners();
  }

  void addTask({
    required String title,
    required String category,
    required String assignee,
    required String dueLabel,
    required TaskPriority priority,
  }) {
    _tasks = [
      FestivalTask(
        id: _nextId('tsk'),
        title: title.trim(),
        category: category.trim(),
        assignee: assignee.trim(),
        dueLabel: dueLabel.trim(),
        priority: priority,
      ),
      ..._tasks,
    ];
    _storage.saveTasks(_tasks);
    notifyListeners();
  }

  void toggleTask(String taskId) {
    _tasks = _tasks
        .map((t) =>
            t.id == taskId ? t.copyWith(isCompleted: !t.isCompleted) : t)
        .toList();
    _storage.saveTasks(_tasks);
    notifyListeners();
  }

  void deleteTask(String taskId) {
    _tasks = _tasks.where((t) => t.id != taskId).toList();
    _storage.saveTasks(_tasks);
    notifyListeners();
  }

  void restoreTask(FestivalTask task) {
    if (_tasks.any((t) => t.id == task.id)) return;
    _tasks = [task, ..._tasks];
    _storage.saveTasks(_tasks);
    notifyListeners();
  }

  void addVolunteer({
    required String name,
    required String role,
    required String shift,
    required String zone,
    String phone = '',
  }) {
    _volunteers = [
      VolunteerMember(
        id: _nextId('vol'),
        name: name.trim(),
        role: role.trim(),
        shift: shift.trim(),
        zone: zone.trim(),
        phone: phone.trim(),
      ),
      ..._volunteers,
    ];
    _storage.saveVolunteers(_volunteers);
    notifyListeners();
  }

  void updateVolunteer(VolunteerMember updated) {
    _volunteers =
        _volunteers.map((v) => v.id == updated.id ? updated : v).toList();
    _storage.saveVolunteers(_volunteers);
    notifyListeners();
  }

  void toggleVolunteerCheckIn(String volunteerId) {
    _volunteers = _volunteers
        .map((v) =>
            v.id == volunteerId ? v.copyWith(isCheckedIn: !v.isCheckedIn) : v)
        .toList();
    _storage.saveVolunteers(_volunteers);
    notifyListeners();
  }

  void deleteVolunteer(String volunteerId) {
    _volunteers = _volunteers.where((v) => v.id != volunteerId).toList();
    _storage.saveVolunteers(_volunteers);
    notifyListeners();
  }

  void restoreVolunteer(VolunteerMember member) {
    if (_volunteers.any((v) => v.id == member.id)) return;
    _volunteers = [member, ..._volunteers];
    _storage.saveVolunteers(_volunteers);
    notifyListeners();
  }

  void addAnnouncement({
    required String title,
    required String message,
    required String author,
    bool isPinned = false,
  }) {
    _announcements = [
      FestivalAnnouncement(
        id: _nextId('ann'),
        title: title.trim(),
        message: message.trim(),
        author: author.trim(),
        timestampLabel: 'Just now',
        isPinned: isPinned,
      ),
      ..._announcements,
    ];
    _storage.saveAnnouncements(_announcements);
    notifyListeners();
  }

  void toggleAnnouncementPin(String announcementId) {
    _announcements = _announcements
        .map((a) =>
            a.id == announcementId ? a.copyWith(isPinned: !a.isPinned) : a)
        .toList();
    _storage.saveAnnouncements(_announcements);
    notifyListeners();
  }

  void deleteAnnouncement(String announcementId) {
    _announcements =
        _announcements.where((a) => a.id != announcementId).toList();
    _storage.saveAnnouncements(_announcements);
    notifyListeners();
  }

  void restoreAnnouncement(FestivalAnnouncement announcement) {
    if (_announcements.any((a) => a.id == announcement.id)) return;
    _announcements = [announcement, ..._announcements];
    _storage.saveAnnouncements(_announcements);
    notifyListeners();
  }
}
