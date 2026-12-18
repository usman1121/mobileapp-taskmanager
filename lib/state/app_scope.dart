import 'package:flutter/widgets.dart';

import 'todo_controller.dart';

/// Dependency-free [InheritedWidget] exposing [TodoController].
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.todoController,
    required this.isDarkMode,
    required this.onThemeToggle,
    required super.child,
  });

  final TodoController todoController;
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in the widget tree.');
    return scope!;
  }

  static TodoController todosOf(BuildContext context) =>
      of(context).todoController;

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return todoController != oldWidget.todoController ||
        isDarkMode != oldWidget.isDarkMode;
  }
}
