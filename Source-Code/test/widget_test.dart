import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:breakfast_habit_streak/app.dart';
import 'package:breakfast_habit_streak/services/breakfast_habit_service.dart';
import 'package:breakfast_habit_streak/storage/breakfast_habit_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen allows a breakfast check-in', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final preferences = await SharedPreferences.getInstance();
    final service = BreakfastHabitService(BreakfastHabitStorage(preferences));
    await tester.pumpWidget(BreakfastHabitApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
    expect(find.text('0 days'), findsOneWidget);
    expect(find.text('I had breakfast'), findsOneWidget);

    await tester.ensureVisible(find.text('I had breakfast'));
    await tester.tap(find.text('I had breakfast'));
    await tester.pumpAndSettle();

    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect((await service.load()).isCompletedOn(DateTime.now()), isTrue);
  });

  testWidgets('Main tabs and secondary routes use the persistent shell', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final preferences = await SharedPreferences.getInstance();
    final service = BreakfastHabitService(BreakfastHabitStorage(preferences));
    await tester.pumpWidget(BreakfastHabitApp(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(
      find.text('See the small wins that make a morning routine.'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Notice the progress you are building, one breakfast at a time.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Private by default'), findsOneWidget);
    expect(find.text('Log in'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
    await tester.ensureVisible(find.text('Breakfast journal'));
    await tester.tap(find.text('Breakfast journal'));
    await tester.pumpAndSettle();
    expect(find.text('Journal'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Breakfast tips'));
    await tester.tap(find.text('Breakfast tips'));
    await tester.pumpAndSettle();
    expect(
      find.text('Simple ideas for making breakfast a little easier.'),
      findsOneWidget,
    );
  });
}
