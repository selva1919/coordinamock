import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/festival_models.dart';
import 'package:rainwater_calculator/providers/festival_controller.dart';
import 'package:rainwater_calculator/services/festival_storage_service.dart';

void main() {
  Future<FestivalController> createController() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return FestivalController(FestivalStorageService(prefs));
  }

  test('Plan CRUD: create, setActive, update, delete, restore', () async {
    final controller = await createController();
    final initialCount = controller.plans.length;

    controller.addPlan(
      name: 'Summer Kite Fest',
      dateRange: 'May 10',
      venue: 'Hilltop Park',
      budgetEstimate: '\$900',
      expectedGuests: 120,
      setActive: true,
    );
    expect(controller.plans.length, initialCount + 1);
    expect(controller.activePlan.name, 'Summer Kite Fest');

    final added = controller.plans.first;
    controller.updatePlan(added.copyWith(venue: 'Central Meadow'));
    expect(controller.activePlan.venue, 'Central Meadow');

    controller.deletePlan(added.id);
    expect(controller.plans.length, initialCount);

    controller.restorePlan(added);
    expect(controller.plans.length, initialCount + 1);
    controller.dispose();
  });

  test('People CRUD: add, toggle check-in, update, delete, restore', () async {
    final controller = await createController();
    final initialCount = controller.volunteers.length;

    controller.addVolunteer(
      name: 'Rohan Das',
      role: 'Sound Tech',
      shift: 'Sat 5–9 PM',
      zone: 'Bandstand',
      phone: '555-0123',
    );
    expect(controller.volunteers.length, initialCount + 1);

    final added = controller.volunteers.first;
    controller.toggleVolunteerCheckIn(added.id);
    expect(controller.volunteers.first.isCheckedIn, isTrue);

    controller.updateVolunteer(added.copyWith(role: 'Lead Sound Tech'));
    expect(controller.volunteers.first.role, 'Lead Sound Tech');

    controller.deleteVolunteer(added.id);
    expect(controller.volunteers.length, initialCount);

    controller.restoreVolunteer(added);
    expect(controller.volunteers.length, initialCount + 1);
    controller.dispose();
  });

  test('Needs CRUD: add, cycle status, update, delete, restore', () async {
    final controller = await createController();
    final initialCount = controller.needs.length;
    final initialTotal = controller.totalNeedsCost;

    controller.addNeed(
      name: 'Extension cords',
      category: 'Power',
      quantity: 4,
      unitCost: 15,
      status: NeedStatus.needed,
    );
    expect(controller.needs.length, initialCount + 1);
    expect(controller.totalNeedsCost, initialTotal + 60);

    final added = controller.needs.first;
    controller.cycleNeedStatus(added.id);
    expect(controller.needs.first.status, NeedStatus.ordered);
    controller.cycleNeedStatus(added.id);
    expect(controller.needs.first.status, NeedStatus.ready);

    controller.updateNeed(added.copyWith(quantity: 6));
    expect(controller.needs.first.totalCost, 90);

    controller.deleteNeed(added.id);
    expect(controller.needs.length, initialCount);

    controller.restoreNeed(added);
    expect(controller.needs.length, initialCount + 1);
    controller.dispose();
  });

  test('Journal CRUD: add, update, delete, restore', () async {
    final controller = await createController();
    final initialCount = controller.journalEntries.length;

    controller.addJournalEntry(
      title: 'Added rain backup plan',
      content: 'Booked Community Hall for Sunday evening.',
      author: 'Committee',
      type: JournalEntryType.decision,
    );
    expect(controller.journalEntries.length, initialCount + 1);

    final added = controller.journalEntries.first;
    controller.updateJournalEntry(
      added.copyWith(type: JournalEntryType.progress),
    );
    expect(controller.journalEntries.first.type, JournalEntryType.progress);

    controller.deleteJournalEntry(added.id);
    expect(controller.journalEntries.length, initialCount);

    controller.restoreJournalEntry(added);
    expect(controller.journalEntries.length, initialCount + 1);
    controller.dispose();
  });

  test('Events, tasks, announcements, and resetAllLocalData', () async {
    final controller = await createController();
    final event = controller.events.first;
    final initialRsvp = event.rsvpCount;
    controller.incrementRsvp(event.id);
    expect(controller.events.first.rsvpCount, initialRsvp + 1);

    final task = controller.tasks.first;
    final wasDone = task.isCompleted;
    controller.toggleTask(task.id);
    expect(controller.tasks.first.isCompleted, !wasDone);

    final notice = controller.announcements.first;
    final wasPinned = notice.isPinned;
    controller.toggleAnnouncementPin(notice.id);
    expect(
      controller.announcements.firstWhere((a) => a.id == notice.id).isPinned,
      !wasPinned,
    );

    await controller.resetAllLocalData();
    expect(controller.festivalName, 'Maple Lights Festival');
    expect(controller.isSignedIn, isFalse);
    controller.dispose();
  });
}
