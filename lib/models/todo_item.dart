import 'package:flutter/foundation.dart';

/// Priority level assigned to a [TodoItem].
enum TodoPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TodoPriority(this.label);

  /// Human-readable display label.
  final String label;
}

/// Immutable representation of a single task in the todo list.
@immutable
class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    this.notes = '',
    this.dueDate,
    this.isDone = false,
    this.priority = TodoPriority.medium,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime? dueDate;
  final bool isDone;
  final TodoPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Returns a copy of this [TodoItem] with the given fields updated.
  TodoItem copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? isDone,
    TodoPriority? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TodoItem &&
        other.id == id &&
        other.title == title &&
        other.notes == notes &&
        other.dueDate == dueDate &&
        other.isDone == isDone &&
        other.priority == priority &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        notes,
        dueDate,
        isDone,
        priority,
        createdAt,
        updatedAt,
      );
}
