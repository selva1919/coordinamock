import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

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
}
