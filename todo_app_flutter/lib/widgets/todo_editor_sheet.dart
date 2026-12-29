// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:todo_app_client/todo_app_client.dart';

class TodoEditorResult {
  final String title;
  final String? description;
  final TodoPriority priority;
  final DateTime? dueDate;
  final bool clearDueDate;

  const TodoEditorResult({
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.clearDueDate,
  });
}

Future<TodoEditorResult?> showTodoEditor(
  BuildContext context, {
  Todo? existing,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 640;
  if (isWide) {
    return showDialog<TodoEditorResult>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: _TodoEditorContent(existing: existing),
        ),
      ),
    );
  }

  return showModalBottomSheet<TodoEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: _TodoEditorContent(existing: existing),
    ),
  );
}

class _TodoEditorContent extends StatefulWidget {
  final Todo? existing;

  const _TodoEditorContent({this.existing});

  @override
  State<_TodoEditorContent> createState() => _TodoEditorContentState();
}

class _TodoEditorContentState extends State<_TodoEditorContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late TodoPriority _priority;
  DateTime? _dueDate;
  bool _clearDueDate = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _priority = widget.existing?.priority ?? TodoPriority.medium;
    _dueDate = widget.existing?.dueDate?.toLocal();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initial = _dueDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(DateTime(2020)) ? now : initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() {
        _dueDate = DateTime(picked.year, picked.month, picked.day, 12);
        _clearDueDate = false;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final desc = _descriptionController.text.trim();
    Navigator.of(context).pop(
      TodoEditorResult(
        title: _titleController.text.trim(),
        description: desc.isEmpty ? null : desc,
        priority: _priority,
        dueDate: _dueDate,
        clearDueDate: _clearDueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existing != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Edit Task' : 'New Task',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              autofocus: !isEditing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'What needs to be done?',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Add context, links, or checklist details',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Priority',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<TodoPriority>(
              segments: const [
                ButtonSegment(
                  value: TodoPriority.low,
                  label: Text('Low'),
                  icon: Icon(Icons.arrow_downward_rounded, size: 16),
                ),
                ButtonSegment(
                  value: TodoPriority.medium,
                  label: Text('Medium'),
                  icon: Icon(Icons.remove_rounded, size: 16),
                ),
                ButtonSegment(
                  value: TodoPriority.high,
                  label: Text('High'),
                  icon: Icon(Icons.priority_high_rounded, size: 16),
                ),
              ],
              selected: {_priority},
              onSelectionChanged: (selection) {
                setState(() => _priority = selection.first);
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDueDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(
                      _dueDate == null
                          ? 'Set due date'
                          : '${_dueDate!.year}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
                if (_dueDate != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Remove due date',
                    onPressed: () {
                      setState(() {
                        _dueDate = null;
                        _clearDueDate = true;
                      });
                    },
                    icon: const Icon(Icons.clear_rounded),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _submit,
                  icon: Icon(
                    isEditing ? Icons.save_outlined : Icons.add_rounded,
                  ),
                  label: Text(isEditing ? 'Save Changes' : 'Add Task'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
