import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:todo_app_client/todo_app_client.dart';

import '../client.dart';
import '../widgets/todo_card.dart';
import '../widgets/todo_editor_sheet.dart';

enum TodoFilter { all, active, completed }

class TodoHomeScreen extends StatefulWidget {
  final Future<void> Function() onSignOut;

  const TodoHomeScreen({super.key, required this.onSignOut});

  @override
  State<TodoHomeScreen> createState() => _TodoHomeScreenState();
}

class _TodoHomeScreenState extends State<TodoHomeScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  TodoFilter _filter = TodoFilter.all;
  String _searchQuery = '';
  List<Todo> _todos = const [];
  TodoStats? _stats;
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _fromCache = false;
  String _cacheSource = '';
  DateTime? _cachedAt;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_loadData());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  bool? get _isCompletedFilter => switch (_filter) {
    TodoFilter.all => null,
    TodoFilter.active => false,
    TodoFilter.completed => true,
  };

  Future<void> _loadData({bool showSpinner = false}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isRefreshing = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        client.todo.getTodos(
          isCompleted: _isCompletedFilter,
          search: _searchQuery.isEmpty ? null : _searchQuery,
        ),
        client.todo.getStats(),
      ]);

      if (!mounted) return;
      final listResponse = results[0] as TodoListResponse;
      final stats = results[1] as TodoStats;

      setState(() {
        _todos = listResponse.todos;
        _stats = stats;
        _fromCache = listResponse.fromCache;
        _cacheSource = listResponse.cacheSource;
        _cachedAt = listResponse.cachedAt;
        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load tasks: $e';
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _searchQuery = value.trim());
      unawaited(_loadData());
    });
  }

  Future<void> _forceRefreshCache() async {
    try {
      await client.todo.invalidateCache();
      await _loadData();
      _showSnack('Cache cleared and reloaded from database.');
    } catch (e) {
      _showSnack('Failed to refresh cache: $e', isError: true);
    }
  }

  Future<void> _createTodo() async {
    final result = await showTodoEditor(context);
    if (result == null) return;

    try {
      await client.todo.createTodo(
        title: result.title,
        description: result.description,
        priority: result.priority,
        dueDate: result.dueDate,
      );
      await _loadData();
      _showSnack('Task added.');
    } catch (e) {
      _showSnack('Could not add task: $e', isError: true);
    }
  }

  Future<void> _editTodo(Todo todo) async {
    final id = todo.id;
    if (id == null) return;

    final result = await showTodoEditor(context, existing: todo);
    if (result == null) return;

    try {
      final updated = await client.todo.updateTodo(
        id: id,
        title: result.title,
        description: result.description,
        priority: result.priority,
        isCompleted: todo.isCompleted,
        dueDate: result.dueDate,
        clearDueDate: result.clearDueDate,
      );
      if (updated == null) {
        _showSnack('Task was no longer available.', isError: true);
      } else {
        _showSnack('Task updated.');
      }
      await _loadData();
    } catch (e) {
      _showSnack('Could not update task: $e', isError: true);
    }
  }

  Future<void> _toggleTodo(Todo todo) async {
    final id = todo.id;
    if (id == null) return;

    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final previous = _todos[index];
    setState(() {
      final updated = List<Todo>.from(_todos);
      updated[index] = previous.copyWith(isCompleted: !previous.isCompleted);
      _todos = updated;
    });

    try {
      await client.todo.toggleTodo(id);
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final reverted = List<Todo>.from(_todos);
        final currentIndex = reverted.indexWhere((t) => t.id == id);
        if (currentIndex != -1) {
          reverted[currentIndex] = previous;
          _todos = reverted;
        }
      });
      _showSnack('Could not update task: $e', isError: true);
    }
  }

  Future<void> _deleteTodo(Todo todo) async {
    final id = todo.id;
    if (id == null) return;

    try {
      await client.todo.deleteTodo(id);
      await _loadData();
      _showSnack('Task deleted.');
    } catch (e) {
      _showSnack('Could not delete task: $e', isError: true);
    }
  }

  Future<void> _clearCompleted() async {
    try {
      final count = await client.todo.clearCompleted();
      await _loadData();
      _showSnack(
        count == 1
            ? 'Cleared 1 completed task.'
            : 'Cleared $count completed tasks.',
      );
    } catch (e) {
      _showSnack('Could not clear completed tasks: $e', isError: true);
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your tasks remain safely synced to your account on the server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onSignOut();
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: isError ? colors.onErrorContainer : colors.onInverseSurface,
          ),
        ),
        backgroundColor: isError
            ? colors.errorContainer
            : colors.inverseSurface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatTime(DateTime? utc) {
    if (utc == null) return '';
    final local = utc.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 800;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: colors.primary),
            const SizedBox(width: 10),
            const Text(
              'Taskflow',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Fetch tasks (uses cache)',
            onPressed: _isRefreshing ? null : () => _loadData(),
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Clear cache & reload from DB',
            onPressed: _isRefreshing ? null : _forceRefreshCache,
            icon: const Icon(Icons.cached_rounded),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _confirmSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: isWide
          ? null
          : FloatingActionButton.extended(
              onPressed: _createTodo,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Task'),
            ),
      body: RefreshIndicator(
        onRefresh: () => _loadData(),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : 16,
                12,
                isWide ? 24 : 16,
                isWide ? 32 : 96,
              ),
              children: [
                _buildCacheStatusBanner(theme, colors, isWide),
                const SizedBox(height: 16),
                _buildStatsRow(theme, colors, isWide),
                const SizedBox(height: 20),
                _buildToolbar(theme, colors, isWide),
                const SizedBox(height: 16),
                if (_errorMessage != null) _buildErrorBanner(colors),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 64),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_todos.isEmpty)
                  _buildEmptyState(theme, colors)
                else
                  ...List.generate(_todos.length, (index) {
                    final todo = _todos[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey('todo-${todo.id ?? index}'),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _deleteTodo(todo),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: colors.onErrorContainer,
                          ),
                        ),
                        child: TodoCard(
                          todo: todo,
                          onToggle: () => _toggleTodo(todo),
                          onEdit: () => _editTodo(todo),
                          onDelete: () => _deleteTodo(todo),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCacheStatusBanner(
    ThemeData theme,
    ColorScheme colors,
    bool isWide,
  ) {
    final badgeBg = _fromCache
        ? colors.tertiaryContainer
        : colors.secondaryContainer;
    final badgeFg = _fromCache
        ? colors.onTertiaryContainer
        : colors.onSecondaryContainer;
    final sourceLabel = _cacheSource.isEmpty
        ? 'initializing'
        : _fromCache
        ? 'Cache HIT · $_cacheSource'
        : 'DB Fetch · cached';

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _fromCache ? Icons.bolt_rounded : Icons.storage_rounded,
                size: 14,
                color: badgeFg,
              ),
              const SizedBox(width: 5),
              Text(
                sourceLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: badgeFg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (_cachedAt != null) ...[
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Snapshot ${_formatTime(_cachedAt)}',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ] else
          const Spacer(),
        if (isWide)
          FilledButton.icon(
            onPressed: _createTodo,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Task'),
          ),
      ],
    );
  }

  Widget _buildStatsRow(ThemeData theme, ColorScheme colors, bool isWide) {
    final stats = _stats;
    final items = [
      ('Total', stats?.total ?? 0, Icons.list_alt_rounded, colors.primary),
      (
        'Active',
        stats?.active ?? 0,
        Icons.radio_button_unchecked_rounded,
        colors.tertiary,
      ),
      (
        'Completed',
        stats?.completed ?? 0,
        Icons.check_circle_outline_rounded,
        Colors.green,
      ),
      (
        'High Priority',
        stats?.highPriority ?? 0,
        Icons.priority_high_rounded,
        colors.error,
      ),
    ];

    return GridView.count(
      crossAxisCount: isWide ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: isWide ? 2.1 : 2.35,
      children: items.map((item) {
        final (label, value, icon, accent) = item;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$value',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildToolbar(ThemeData theme, ColorScheme colors, bool isWide) {
    final searchField = TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search tasks...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                  unawaited(_loadData());
                },
                icon: const Icon(Icons.clear_rounded),
              ),
        isDense: true,
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
      ),
    );

    final filterSegments = SegmentedButton<TodoFilter>(
      segments: const [
        ButtonSegment(value: TodoFilter.all, label: Text('All')),
        ButtonSegment(value: TodoFilter.active, label: Text('Active')),
        ButtonSegment(value: TodoFilter.completed, label: Text('Done')),
      ],
      selected: {_filter},
      onSelectionChanged: (selection) {
        setState(() => _filter = selection.first);
        unawaited(_loadData());
      },
    );

    final canClearCompleted = (_stats?.completed ?? 0) > 0;
    final clearButton = canClearCompleted
        ? TextButton.icon(
            onPressed: _clearCompleted,
            icon: const Icon(Icons.cleaning_services_outlined, size: 18),
            label: const Text('Clear done'),
          )
        : null;

    if (isWide) {
      return Row(
        children: [
          Expanded(child: searchField),
          const SizedBox(width: 12),
          filterSegments,
          if (clearButton != null) ...[
            const SizedBox(width: 8),
            clearButton,
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        searchField,
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: filterSegments),
            if (clearButton != null) ...[
              const SizedBox(width: 6),
              clearButton,
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(ColorScheme colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: () => _loadData(showSpinner: true),
            child: Text(
              'Retry',
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colors) {
    final hasFilters =
        _filter != TodoFilter.all || _searchQuery.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasFilters ? Icons.search_off_rounded : Icons.task_alt_rounded,
              size: 32,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No matching tasks' : 'All clear for now',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasFilters
                ? 'Try clearing your search or switching the filter.'
                : 'Create your first task and it will sync across Android, iOS, and Web.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          if (hasFilters)
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _filter = TodoFilter.all;
                });
                unawaited(_loadData());
              },
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Reset filters'),
            )
          else
            FilledButton.icon(
              onPressed: _createTodo,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first task'),
            ),
        ],
      ),
    );
  }
}
