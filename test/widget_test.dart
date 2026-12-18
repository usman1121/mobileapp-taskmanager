import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/models/todo_item.dart';
import 'package:todo_app/routing/app_router.dart';
import 'package:todo_app/state/todo_controller.dart';

void main() {
  group('TodoController', () {
    test('supports add, toggle, edit, dueDate, filter, and delete with undo', () {
      final controller = TodoController(initialItems: const []);
      expect(controller.totalCount, 0);

      final due = DateTime(2026, 12, 25);
      final added = controller.addTodo(
        title: '  Buy milk  ',
        notes: '  Oat milk  ',
        dueDate: due,
        priority: TodoPriority.high,
      );
      expect(added.title, 'Buy milk');
      expect(added.notes, 'Oat milk');
      expect(added.dueDate, due);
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
        clearDueDate: true,
        priority: TodoPriority.low,
      );
      expect(updated, isTrue);
      expect(controller.findById(added.id)?.title, 'Buy almond milk');
      expect(controller.findById(added.id)?.dueDate, isNull);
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

  group('TodoApp spec flows', () {
    testWidgets(
      'empty state -> add with due date & disabled save -> checkbox strikethrough -> detail delete',
      (tester) async {
        final todoController = TodoController(initialItems: const []);

        await tester.pumpWidget(TodoApp(todoController: todoController));
        await tester.pumpAndSettle();

        // Empty state with "Add your first todo"
        expect(find.text('Nothing on your list yet'), findsOneWidget);
        expect(find.text('Add your first todo'), findsOneWidget);

        // Open new todo (/todo/new) via + Add button
        await tester.tap(find.text('Add task'));
        await tester.pumpAndSettle();
        expect(find.text('New Todo'), findsOneWidget);

        // Save button is disabled while title is empty
        final saveButtonFinder = find.widgetWithText(FilledButton, 'Save');
        expect(tester.widget<FilledButton>(saveButtonFinder).onPressed, isNull);

        // Entering a title enables Save
        await tester.enterText(
          find.byType(TextFormField).first,
          'Prepare demo video',
        );
        await tester.pump();
        expect(
          tester.widget<FilledButton>(saveButtonFinder).onPressed,
          isNotNull,
        );

        // Pick a due date using showDatePicker
        await tester.tap(find.text('No due date'));
        await tester.pumpAndSettle();
        expect(find.byType(DatePickerDialog), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.text('No due date'), findsNothing);

        // Save and return to list
        await tester.tap(saveButtonFinder);
        await tester.pumpAndSettle();

        expect(find.text('FocusList'), findsOneWidget);
        expect(find.text('Prepare demo video'), findsOneWidget);
        expect(find.byType(Checkbox), findsOneWidget);
        expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);

        // Toggle checkbox marks done & strikes through title
        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();
        expect(find.text('1 of 1 tasks complete'), findsOneWidget);
        final titleStyle = DefaultTextStyle.of(
          tester.element(find.text('Prepare demo video')),
        ).style;
        expect(titleStyle.decoration, TextDecoration.lineThrough);

        // Open detail screen (/todo/:id), verify Delete button exists and works
        await tester.tap(find.text('Prepare demo video'));
        await tester.pumpAndSettle();
        expect(find.text('Edit Todo'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(find.text('Prepare demo video'), findsNothing);
        expect(find.text('Task deleted'), findsOneWidget);
        expect(find.text('UNDO'), findsOneWidget);

        // Wait for auto-dismiss
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('UNDO'), findsNothing);
      },
    );

    testWidgets('navigating to /todo/:id with unknown id shows "Todo not found"', (
      tester,
    ) async {
      final todoController = TodoController(initialItems: const []);

      await tester.pumpWidget(TodoApp(todoController: todoController));
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(AppRoutes.todoDetail('missing-id'));
      await tester.pumpAndSettle();

      expect(find.text('Todo not found'), findsWidgets);
    });
  });
}
