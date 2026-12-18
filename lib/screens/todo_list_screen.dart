import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../routing/app_router.dart';
import '../state/app_scope.dart';
import '../state/todo_controller.dart';
import '../widgets/todo_card.dart';

/// Screen 1: A focused list with completion progress and a quick add action.
class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key});

  Future<void> _openTaskForm(
    BuildContext context,
    TodoController controller, {
    String? todoId,
  }) async {
    final routeName =
        todoId == null ? AppRoutes.todoNew : AppRoutes.todoDetail(todoId);
    final result = await Navigator.of(context).pushNamed<Object?>(routeName);
    if (!context.mounted) return;
    if (result is DeletedTodoRecord) {
      _showUndoSnackBar(context, controller, result);
    }
  }

  void _showUndoSnackBar(
    BuildContext context,
    TodoController controller,
    DeletedTodoRecord record,
  ) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Task deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => controller.undoDelete(record),
          ),
        ),
      );
  }

  void _deleteTask(
    BuildContext context,
    TodoController controller,
    TodoItem item,
  ) {
    final record = controller.deleteTodo(item.id);
    if (record == null) return;
    _showUndoSnackBar(context, controller, record);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final controller = app.todoController;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusList'),
        actions: [
          IconButton(
            tooltip: app.isDarkMode ? 'Use light theme' : 'Use dark theme',
            onPressed: app.onThemeToggle,
            icon: Icon(
              app.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final items = controller.filteredItems;
          final done = controller.completedCount;
          final total = controller.totalCount;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      total == 0
                          ? 'A little progress, one task at a time.'
                          : '$done of $total tasks complete',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: controller.progress),
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        builder: (context, progress, _) =>
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Tasks',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: TodoFilter.values.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter.label),
                        selected: controller.filter == filter,
                        onSelected: (_) => controller.setFilter(filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: items.isEmpty && total == 0
                      ? _EmptyTasks(
                          key: const ValueKey('empty'),
                          onAdd: () => _openTaskForm(context, controller),
                        )
                      : items.isEmpty
                      ? Center(
                          key: ValueKey('no_${controller.filter.name}'),
                          child: Text(
                            controller.filter == TodoFilter.active
                                ? 'No active tasks'
                                : 'No completed tasks',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        )
                      : ListView.separated(
                          key: const ValueKey('tasks'),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return TodoCard(
                              key: ValueKey(item.id),
                              item: item,
                              onToggle: () => controller.toggleTodo(item.id),
                              onEdit: () => _openTaskForm(
                                context,
                                controller,
                                todoId: item.id,
                              ),
                              onDelete: () =>
                                  _deleteTask(context, controller, item),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(context, controller),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add task'),
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 48,
              color: colors.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Nothing on your list yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Add a task to get started.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first todo'),
            ),
          ],
        ),
      ),
    );
  }
}
