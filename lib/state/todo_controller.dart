import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/todo_item.dart';

/// Filter options for displaying tasks on the main todo list screen.
enum TodoFilter {
  all('All'),
  active('Active'),
  done('Done');

  const TodoFilter(this.label);

  final String label;
}

/// Captures a deleted task and its previous position for Undo restoration.
@immutable
class DeletedTodoRecord {
  const DeletedTodoRecord({required this.item, required this.index});

  final TodoItem item;
  final int index;
}

/// Manages the todo list state, filtering, CRUD mutations, and Undo support.
class TodoController extends ChangeNotifier {
  TodoController({List<TodoItem>? initialItems}) {
    if (initialItems != null) {
      _items.addAll(initialItems);
    }
  }

  final List<TodoItem> _items = <TodoItem>[];
  TodoFilter _filter = TodoFilter.all;
  DeletedTodoRecord? _lastDeleted;
  int _nextIdCounter = 1;

  /// Unmodifiable list of all tasks.
  UnmodifiableListView<TodoItem> get items => UnmodifiableListView(_items);

  /// Active filter applied to [filteredItems].
  TodoFilter get filter => _filter;

  /// Tasks matching the current [filter].
  List<TodoItem> get filteredItems {
    switch (_filter) {
      case TodoFilter.all:
        return List<TodoItem>.unmodifiable(_items);
      case TodoFilter.active:
        return List<TodoItem>.unmodifiable(
          _items.where((item) => !item.isDone),
        );
      case TodoFilter.done:
        return List<TodoItem>.unmodifiable(_items.where((item) => item.isDone));
    }
  }

  int get totalCount => _items.length;

  int get completedCount => _items.where((item) => item.isDone).length;

  int get activeCount => totalCount - completedCount;

  /// Completion ratio in [0.0, 1.0].
  double get progress => totalCount == 0 ? 0.0 : completedCount / totalCount;

  bool get canUndoDelete => _lastDeleted != null;

  TodoItem? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void setFilter(TodoFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  /// Creates and prepends a new task, returning the created [TodoItem].
  TodoItem addTodo({
    required String title,
    String notes = '',
    DateTime? dueDate,
    TodoPriority priority = TodoPriority.medium,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title cannot be empty');
    }

    final now = DateTime.now();
    final newItem = TodoItem(
      id: 'todo_${now.microsecondsSinceEpoch}_${_nextIdCounter++}',
      title: trimmedTitle,
      notes: notes.trim(),
      dueDate: dueDate,
      priority: priority,
      createdAt: now,
      updatedAt: now,
    );

    _items.insert(0, newItem);
    notifyListeners();
    return newItem;
  }

  /// Updates an existing task by [id]. Returns true if found and updated.
  bool updateTodo({
    required String id,
    required String title,
    String notes = '',
    DateTime? dueDate,
    bool clearDueDate = false,
    TodoPriority priority = TodoPriority.medium,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title cannot be empty');
    }

    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    _items[index] = _items[index].copyWith(
      title: trimmedTitle,
      notes: notes.trim(),
      dueDate: dueDate,
      clearDueDate: clearDueDate,
      priority: priority,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    return true;
  }

  /// Toggles completion status for the task matching [id].
  void toggleTodo(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final current = _items[index];
    _items[index] = current.copyWith(
      isDone: !current.isDone,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Removes the task matching [id] and stores it for Undo.
  DeletedTodoRecord? deleteTodo(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return null;

    final removed = _items.removeAt(index);
    final record = DeletedTodoRecord(item: removed, index: index);
    _lastDeleted = record;
    notifyListeners();
    return record;
  }

  /// Restores the last deleted task (or [record] if specified) to its previous slot.
  bool undoDelete([DeletedTodoRecord? record]) {
    final target = record ?? _lastDeleted;
    if (target == null) return false;

    // Avoid inserting a duplicate if it was already restored.
    if (_items.any((item) => item.id == target.item.id)) {
      if (identical(target, _lastDeleted) || target == _lastDeleted) {
        _lastDeleted = null;
      }
      return false;
    }

    final insertIndex = target.index.clamp(0, _items.length);
    _items.insert(insertIndex, target.item);
    if (_lastDeleted?.item.id == target.item.id) {
      _lastDeleted = null;
    }
    notifyListeners();
    return true;
  }
}
