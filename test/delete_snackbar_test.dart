import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/models/todo_item.dart';
import 'package:todo_app/state/todo_controller.dart';

void main() {
  testWidgets('delete SnackBar auto-dismisses after timeout without tapping UNDO', (
    tester,
  ) async {
    final now = DateTime(2026);
    final controller = TodoController(
      initialItems: [
        TodoItem(
          id: 't1',
          title: 'Sample task',
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );

    await tester.pumpWidget(TodoApp(todoController: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();

    expect(find.text('Task deleted'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);
    expect(controller.totalCount, 0);

    // Wait past the default 4s SnackBar duration and exit animation.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Task deleted'), findsNothing);
    expect(find.text('UNDO'), findsNothing);
    expect(controller.totalCount, 0);
  });

  testWidgets('tapping UNDO before timeout restores task and dismisses SnackBar', (
    tester,
  ) async {
    final now = DateTime(2026);
    final controller = TodoController(
      initialItems: [
        TodoItem(
          id: 't1',
          title: 'Sample task',
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );

    await tester.pumpWidget(TodoApp(todoController: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete task'));
    await tester.pumpAndSettle();

    expect(find.text('UNDO'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('Sample task'), findsOneWidget);
    expect(find.text('UNDO'), findsNothing);
    expect(controller.totalCount, 1);
  });
}
