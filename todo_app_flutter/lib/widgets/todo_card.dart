// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:todo_app_client/todo_app_client.dart';

class TodoCard extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  bool get _isOverdue {
    final due = todo.dueDate;
    if (due == null || todo.isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueLocal = due.toLocal();
    final dueDay = DateTime(dueLocal.year, dueLocal.month, dueLocal.day);
    return dueDay.isBefore(today);
  }

  String _formatDueDate(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(local.year, local.month, local.day);
    final diff = dueDay.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final suffix = local.year == now.year ? '' : ', ${local.year}';
    return '${months[local.month - 1]} ${local.day}$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final (priorityLabel, priorityBg, priorityFg) = switch (todo.priority) {
      TodoPriority.high => (
        'High',
        isDark ? const Color(0xFF4A1D24) : const Color(0xFFFEE4E2),
        isDark ? const Color(0xFFFDA29B) : const Color(0xFFB42318),
      ),
      TodoPriority.medium => (
        'Medium',
        isDark ? const Color(0xFF423012) : const Color(0xFFFEF0C7),
        isDark ? const Color(0xFFFEC84B) : const Color(0xFFB54708),
      ),
      TodoPriority.low => (
        'Low',
        isDark ? const Color(0xFF17362A) : const Color(0xFFD1FADF),
        isDark ? const Color(0xFF6CE9A6) : const Color(0xFF067647),
      ),
    };

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: todo.isCompleted
          ? colors.surfaceContainerLow
          : colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: _isOverdue
              ? colors.error.withValues(alpha: 0.45)
              : colors.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: todo.isCompleted,
                onChanged: (_) => onToggle(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: todo.isCompleted
                              ? colors.onSurfaceVariant
                              : colors.onSurface,
                        ),
                      ),
                      if (todo.description != null &&
                          todo.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            decoration: todo.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: priorityBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              priorityLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: priorityFg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (todo.dueDate != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _isOverdue
                                    ? colors.errorContainer
                                    : colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_today_rounded,
                                    size: 12,
                                    color: _isOverdue
                                        ? colors.onErrorContainer
                                        : colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatDueDate(todo.dueDate!),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: _isOverdue
                                          ? colors.onErrorContainer
                                          : colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: 'Edit task',
                onPressed: onEdit,
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: colors.error,
                ),
                tooltip: 'Delete task',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
