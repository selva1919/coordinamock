import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/festival_models.dart';
import 'package:rainwater_calculator/providers/festival_controller.dart';
import 'package:rainwater_calculator/services/festival_storage_service.dart';

void main() {
  test('Offline SharedPreferences persists data across app restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = FestivalStorageService(prefs);

    final firstSession = FestivalController(storage);
    firstSession.signIn('coordinator@gmail.com');
    firstSession.addPlan(
      name: 'Autumn Harvest Night',
      dateRange: 'Oct 18',
      venue: 'West Park',
      budgetEstimate: '\$1,500',
      expectedGuests: 240,
      setActive: true,
    );
    firstSession.addNeed(
      name: 'Canopy tents',
      category: 'Shelter',
      quantity: 4,
      unitCost: 45,
      status: NeedStatus.ordered,
    );
    firstSession.addJournalEntry(
      title: 'Confirmed permit',
      content: 'City office approved sound permit until 10 PM.',
      author: 'coordinator@gmail.com',
      type: JournalEntryType.decision,
    );
    firstSession.cycleThemeMode();
    firstSession.dispose();

    // Simulate restarting the app with a brand-new controller reading prefs
    final restartedPrefs = await SharedPreferences.getInstance();
    final restarted = FestivalController(
      FestivalStorageService(restartedPrefs),
    );

    expect(restarted.userEmail, 'coordinator@gmail.com');
    expect(restarted.festivalName, 'Autumn Harvest Night');
    expect(
      restarted.needs.any((n) => n.name == 'Canopy tents'),
      isTrue,
    );
    expect(
      restarted.journalEntries.any((j) => j.title == 'Confirmed permit'),
      isTrue,
    );
    expect(restarted.themeMode.name, 'light');
    restarted.dispose();
  });

  test('Corrupted JSON falls back cleanly to seed data', () async {
    SharedPreferences.setMockInitialValues({
      'coordina_plans_v1': '{invalid-json',
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = FestivalController(FestivalStorageService(prefs));

    expect(controller.plans, isNotEmpty);
    expect(controller.festivalName, 'Maple Lights Festival');
    controller.dispose();
  });
}
