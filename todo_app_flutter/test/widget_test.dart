// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/widgets/todo_card.dart';
import 'package:todo_app_client/todo_app_client.dart';

void main() {
  testWidgets('TodoCard renders title, description, priority, and callbacks', (
    tester,
  ) async {
    var toggled = false;
    var edited = false;
    var deleted = false;

    final now = DateTime.now().toUtc();
    final todo = Todo(
      id: 1,
      userId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
      title: 'Ship Serverpod app',
      description: 'Verify Android, iOS, and Web builds',
      isCompleted: false,
      priority: TodoPriority.high,
      dueDate: now,
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoCard(
            todo: todo,
            onToggle: () => toggled = true,
            onEdit: () => edited = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    expect(find.text('Ship Serverpod app'), findsOneWidget);
    expect(find.text('Verify Android, iOS, and Web builds'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    expect(toggled, isTrue);

    await tester.tap(find.byTooltip('Edit task'));
    expect(edited, isTrue);

    await tester.tap(find.byTooltip('Delete task'));
    expect(deleted, isTrue);
  });
}
