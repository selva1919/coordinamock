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
}
