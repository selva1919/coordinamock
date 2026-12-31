import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/widgets/coordina_logo.dart';

void main() {
  testWidgets('Coordina app renders 5 navigation tabs', (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    expect(find.text('Coordina'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Team'), findsOneWidget);
    expect(find.text('Updates'), findsWidgets);
  });

  testWidgets('Switching tabs displays schedule and tasks screens',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Festival schedule'), findsOneWidget);
    expect(find.text('Opening Lantern Parade'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Coordination tasks'), findsOneWidget);
    expect(find.text('Readiness progress'), findsOneWidget);
  });

  testWidgets('Home screen displays quick actions and venue map card',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    final homeScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Quick actions'),
      200,
      scrollable: homeScrollable,
    );
    expect(find.text('Quick actions'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Google Maps Venue'),
      200,
      scrollable: homeScrollable,
    );
    expect(find.text('Google Maps Venue'), findsOneWidget);
    expect(find.text('Navigate'), findsOneWidget);
  });

  testWidgets('Splash screen shows logo and transitions on tap',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp(showSplash: true));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CoordinaLogo), findsOneWidget);
    expect(find.text('Coordina'), findsOneWidget);
    expect(find.text('Together, every festival shines'), findsOneWidget);

    await tester.tap(find.text('Coordina'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule'), findsOneWidget);
  });

  testWidgets('Login validates Gmail and opens dashboard', (tester) async {
    await tester.pumpWidget(const CoordinaApp(requireLogin: true));
    expect(find.text('Welcome to Coordina'), findsOneWidget);

    await tester.tap(find.text('Sign in with Gmail'));
    await tester.pump();
    expect(find.text('Please enter your Gmail address'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@gmail.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'secret123',
    );
    await tester.tap(find.text('Sign in with Gmail'));
    await tester.pumpAndSettle();

    expect(find.text('Readiness dashboard'), findsOneWidget);
    await tester.tap(find.text('Readiness dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Overall festival readiness'), findsOneWidget);
    expect(find.text('Total plans'), findsOneWidget);
    expect(find.text('Completed needs'), findsOneWidget);
    expect(find.text('Pending tasks'), findsOneWidget);
  });

  testWidgets('Festival plans screen lists plans and adds a new plan',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    await tester.tap(find.text('Festival plans'));
    await tester.pumpAndSettle();

    expect(find.text('Maple Lights Festival'), findsOneWidget);
    expect(find.text('Spring Blossom Market'), findsOneWidget);

    await tester.tap(find.text('Add plan'));
    await tester.pumpAndSettle();

    expect(find.text('Add festival details'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Festival name'),
      'Winter Lantern Gala',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Date'),
      'Dec 20, 2026',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'North Park Lawn',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Budget'),
      '2200',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Evening lantern walk with acoustic performances.',
    );
    await tester.scrollUntilVisible(
      find.text('Save festival plan'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Save festival plan'));
    await tester.pumpAndSettle();

    expect(find.text('Winter Lantern Gala'), findsOneWidget);
  });

  testWidgets('Needs screen shows items and adds a new requirement',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    await tester.tap(find.text('Needs'));
    await tester.pumpAndSettle();

    expect(find.text('Festival needs'), findsOneWidget);
    expect(find.text('Folding chairs'), findsOneWidget);

    await tester.tap(find.text('Add need'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Requirement name'),
      'Portable microphones',
    );
    await tester.tap(find.text('Save requirement'));
    await tester.pumpAndSettle();

    expect(find.text('Portable microphones'), findsOneWidget);
  });

  testWidgets('Journal screen shows entries and adds a decision',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();

    expect(find.text('Festival journal'), findsOneWidget);
    expect(find.text('Approved pedestrian-only hours'), findsOneWidget);

    await tester.tap(find.text('New entry'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Entry title'),
      'Extended stage lighting test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Details'),
      'All bandstand lights tested cleanly for 2 hours.',
    );
    await tester.tap(find.text('Save entry'));
    await tester.pumpAndSettle();

    expect(find.text('Extended stage lighting test'), findsOneWidget);
  });

  testWidgets('Deleting an event shows Undo snackbar and restores it',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Opening Lantern Parade'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete event').first);
    await tester.pumpAndSettle();

    expect(find.text('Delete event?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Opening Lantern Parade'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Opening Lantern Parade'), findsOneWidget);
  });

  testWidgets('Global search finds plans, people, needs, and journal entries',
      (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    await tester.tap(find.byTooltip('Search all records'));
    await tester.pumpAndSettle();

    expect(find.text('Search Coordina'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Maple');
    await tester.pumpAndSettle();
    expect(find.text('Maple Lights Festival'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Meera');
    await tester.pumpAndSettle();
    expect(find.text('Meera Nair'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'chairs');
    await tester.pumpAndSettle();
    expect(find.text('Folding chairs'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'pedestrian');
    await tester.pumpAndSettle();
    expect(find.text('Approved pedestrian-only hours'), findsOneWidget);
  });

  testWidgets('Comparison screen compares two festival plans', (tester) async {
    await tester.pumpWidget(const CoordinaApp());
    await tester.tap(find.text('Festival plans'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Compare plans'));
    await tester.pumpAndSettle();

    expect(find.text('Compare festivals'), findsOneWidget);
    expect(find.text('Budget'), findsOneWidget);
    expect(find.text('People (expected guests)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Readiness score'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Estimated needs cost'), findsOneWidget);
    expect(find.text('Readiness score'), findsOneWidget);
  });
}
