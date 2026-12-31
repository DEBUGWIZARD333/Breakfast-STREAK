import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:breakfast_habit_streak/app.dart';
import 'package:breakfast_habit_streak/services/breakfast_habit_service.dart';
import 'package:breakfast_habit_streak/storage/breakfast_habit_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen allows a breakfast check-in', (tester) async {
    final preferences = await SharedPreferences.getInstance();
    final service = BreakfastHabitService(BreakfastHabitStorage(preferences));
    await tester.pumpWidget(BreakfastHabitApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
    expect(find.text('0 days'), findsOneWidget);
    expect(find.text('I had breakfast'), findsOneWidget);

    await tester.tap(find.text('I had breakfast'));
    await tester.pumpAndSettle();

    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect((await service.load()).isCompletedOn(DateTime.now()), isTrue);
  });
}
