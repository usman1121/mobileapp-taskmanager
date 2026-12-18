import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/models/todo_item.dart';
import 'package:todo_app/state/todo_controller.dart';

void main() {
  group('TodoController', () {
    test('supports add, toggle, edit, filter, and delete with undo', () {
      final controller = TodoController(initialItems: const []);
      expect(controller.totalCount, 0);

      final added = controller.addTodo(
        title: '  Buy milk  ',
        notes: '  Oat milk  ',
        priority: TodoPriority.high,
      );
      expect(added.title, 'Buy milk');
      expect(added.notes, 'Oat milk');
      expect(controller.totalCount, 1);

      controller.toggleTodo(added.id);
      expect(controller.findById(added.id)?.isDone, isTrue);
      expect(controller.completedCount, 1);

      controller.setFilter(TodoFilter.active);
      expect(controller.filteredItems, isEmpty);
      controller.setFilter(TodoFilter.done);
      expect(controller.filteredItems.length, 1);
      controller.setFilter(TodoFilter.all);

      final updated = controller.updateTodo(
        id: added.id,
        title: 'Buy almond milk',
        priority: TodoPriority.low,
      );
      expect(updated, isTrue);
      expect(controller.findById(added.id)?.title, 'Buy almond milk');
      expect(controller.findById(added.id)?.priority, TodoPriority.low);

      final deleted = controller.deleteTodo(added.id);
      expect(deleted, isNotNull);
      expect(controller.totalCount, 0);

      final restored = controller.undoDelete(deleted);
      expect(restored, isTrue);
      expect(controller.totalCount, 1);
      expect(controller.findById(added.id)?.title, 'Buy almond milk');
    });
  });

  group('TodoApp 2-screen flows', () {
    testWidgets('exercises add -> mark done -> delete with Undo -> edit',
        (tester) async {
      final todoController = TodoController(initialItems: const []);

      await tester.pumpWidget(
        TodoApp(todoController: todoController),
      );
      await tester.pumpAndSettle();

      // Empty state initially
      expect(find.text('Nothing on your list yet'), findsOneWidget);

      // 1. ADD: Navigate to Screen 2 and create a task
      await tester.tap(find.text('Add task'));
      await tester.pumpAndSettle();

      expect(find.text('New Task'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Prepare demo video',
      );
      await tester.tap(find.text('Create Task'));
      await tester.pumpAndSettle();

      expect(find.text('FocusList'), findsOneWidget);
      expect(find.text('Prepare demo video'), findsOneWidget);
      expect(find.text('0 of 1 tasks complete'), findsOneWidget);

      // 2. MARK DONE: Toggle completion
      await tester.tap(find.bySemanticsLabel('Mark task as done'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 1 tasks complete'), findsOneWidget);

      // 3. DELETE WITH UNDO: Delete task and restore via SnackBar UNDO
      await tester.tap(find.byTooltip('Delete task'));
      await tester.pumpAndSettle();

      expect(find.text('Prepare demo video'), findsNothing);
      expect(find.text('UNDO'), findsOneWidget);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();

      expect(find.text('Prepare demo video'), findsOneWidget);
      expect(find.text('All tasks completed!'), findsOneWidget);

      // 4. EDIT: Tap task card to navigate to Screen 2 in edit mode
      await tester.tap(find.text('Prepare demo video'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Task'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Record 1-minute Loom video',
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Record 1-minute Loom video'), findsOneWidget);
      expect(find.text('Prepare demo video'), findsNothing);
    });
  });
}
