import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';

/// Screen 2: Dedicated Add / Edit todo screen reached via named routing.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.todoId});

  /// Non-null when editing an existing todo; null when creating a new one.
  final String? todoId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  DateTime? _dueDate;
  bool _initialized = false;
  bool _missingTask = false;

  bool get _isEditing => widget.todoId != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    if (widget.todoId != null) {
      final existing = AppScope.todosOf(context).findById(widget.todoId!);
      if (existing == null) {
        _missingTask = true;
      } else {
        _titleController.text = existing.title;
        _notesController.text = existing.notes;
        _dueDate = existing.dueDate;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initial = _dueDate ?? DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(2000);
    final lastDate = DateTime(2100);
    final clampedInitial = initial.isBefore(firstDate)
        ? firstDate
        : (initial.isAfter(lastDate) ? lastDate : initial);

    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = AppScope.todosOf(context);
    if (_isEditing) {
      controller.updateTodo(
        id: widget.todoId!,
        title: _titleController.text,
        notes: _notesController.text,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null,
      );
    } else {
      controller.addTodo(
        title: _titleController.text,
        notes: _notesController.text,
        dueDate: _dueDate,
      );
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    if (widget.todoId == null) return;
    final record = AppScope.todosOf(context).deleteTodo(widget.todoId!);
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (_missingTask) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo not found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 48),
                const SizedBox(height: 12),
                const Text('Todo not found'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dueDateLabel = _dueDate == null
        ? 'No due date'
        : MaterialLocalizations.of(context).formatMediumDate(_dueDate!);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Todo' : 'New Todo')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Text(
                _isEditing ? 'Make a quick change.' : 'What needs to get done?',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                textInputAction: TextInputAction.next,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g., Buy groceries',
                  prefixIcon: Icon(Icons.task_alt_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                minLines: 3,
                maxLines: 5,
                maxLength: 240,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Add helpful context or subtasks...',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 44),
                    child: Icon(Icons.notes_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDueDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Due date (optional)',
                    prefixIcon: const Icon(Icons.calendar_today_rounded),
                    suffixIcon: _dueDate == null
                        ? null
                        : IconButton(
                            tooltip: 'Clear due date',
                            onPressed: () => setState(() => _dueDate = null),
                            icon: const Icon(Icons.close_rounded),
                          ),
                    border: const OutlineInputBorder(),
                  ),
                  child: Text(
                    dueDateLabel,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: _dueDate == null
                          ? colors.onSurfaceVariant
                          : colors.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _titleController,
                builder: (context, value, _) {
                  final hasTitle = value.text.trim().isNotEmpty;
                  return FilledButton.icon(
                    onPressed: hasTitle ? _save : null,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Save'),
                  );
                },
              ),
              if (_isEditing) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.error,
                    side: BorderSide(color: colors.error),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete'),
                ),
              ],
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
