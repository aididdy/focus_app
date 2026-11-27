import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focus_app/main.dart';

/// The buddy character animates forever, so pumpAndSettle() would never
/// finish. Instead, pump frames for a fixed time (enough for dialogs
/// to open/close and for SharedPreferences to load).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Create, edit and delete a task', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await settle(tester);

    // CREATE
    await tester.enterText(
        find.byKey(const Key('taskInput')), 'Read chapter 1');
    await tester.tap(find.byKey(const Key('addTaskButton')));
    await settle(tester);
    expect(find.text('Read chapter 1'), findsOneWidget);

    // UPDATE
    await tester.tap(find.byTooltip('Edit task'));
    await settle(tester);
    await tester.enterText(
        find.byKey(const Key('editTaskInput')), 'Read chapter 2');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Read chapter 2'), findsOneWidget);
    expect(find.text('Read chapter 1'), findsNothing);

    // DELETE
    await tester.tap(find.byTooltip('Delete task'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(find.text('No tasks yet. Add one above to get started!'),
        findsOneWidget);
  });

  testWidgets('Tasks are saved and reloaded after restart',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await settle(tester);

    await tester.enterText(find.byKey(const Key('taskInput')), 'Task A');
    await tester.tap(find.byKey(const Key('addTaskButton')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('taskInput')), 'Task B');
    await tester.tap(find.byKey(const Key('addTaskButton')));
    await settle(tester);

    // Simulate a full restart: throw the widget tree away and build it again.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const MyApp());
    await settle(tester);

    expect(find.text('Task A'), findsOneWidget);
    expect(find.text('Task B'), findsOneWidget);
  });
}
