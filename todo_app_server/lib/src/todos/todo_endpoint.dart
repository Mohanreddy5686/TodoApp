import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';

/// Authenticated CRUD endpoint for user-owned todos with global caching.
///
/// Uses `session.caches.global`, which is backed by Redis when
/// `redis.enabled: true` and transparently falls back to an in-memory cache
/// during local development without Redis.
class TodoEndpoint extends Endpoint {
  static const Duration _cacheLifetime = Duration(minutes: 2);
  static const int _maxTitleLength = 200;
  static const int _maxDescriptionLength = 2000;

  @override
  bool get requireLogin => true;

  UuidValue _requireUserId(Session session) {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw StateError('Authentication required.');
    }
    return authInfo.authUserId;
  }

  String _todosCacheKey(UuidValue userId) => 'todos:${userId.uuid}';

  String _statsCacheKey(UuidValue userId) => 'todo_stats:${userId.uuid}';

  String _activeCacheBackend(Session session) {
    final redis = session.serverpod.config.redis;
    return (redis != null && redis.enabled) ? 'redis' : 'memory';
  }

  Future<void> _invalidateUserCaches(Session session, UuidValue userId) async {
    await session.caches.global.invalidateKey(_todosCacheKey(userId));
    await session.caches.global.invalidateKey(_statsCacheKey(userId));
  }

  /// Returns the current user's todos, optionally filtered by completion state
  /// or search query. Full user lists are cached per user ID.
  Future<TodoListResponse> getTodos(
    Session session, {
    bool? isCompleted,
    String? search,
  }) async {
    final userId = _requireUserId(session);
    final cacheKey = _todosCacheKey(userId);

    var response = await session.caches.global.get<TodoListResponse>(cacheKey);
    if (response != null) {
      response = response.copyWith(
        fromCache: true,
        cacheSource: _activeCacheBackend(session),
      );
    } else {
      final rows = await Todo.db.find(
        session,
        where: (t) => t.userId.equals(userId),
        orderByList: (t) => [
          t.isCompleted.asc(),
          t.updatedAt.desc(),
        ],
      );

      final snapshot = TodoListResponse(
        todos: rows,
        fromCache: false,
        cachedAt: DateTime.now().toUtc(),
        cacheSource: 'database',
      );

      await session.caches.global.put(
        cacheKey,
        snapshot,
        lifetime: _cacheLifetime,
      );
      response = snapshot;
    }

    final normalizedSearch = search?.trim().toLowerCase() ?? '';
    final filtered = response.todos.where((todo) {
      if (isCompleted != null && todo.isCompleted != isCompleted) {
        return false;
      }
      if (normalizedSearch.isNotEmpty) {
        final inTitle = todo.title.toLowerCase().contains(normalizedSearch);
        final inDesc = (todo.description ?? '').toLowerCase().contains(
          normalizedSearch,
        );
        if (!inTitle && !inDesc) {
          return false;
        }
      }
      return true;
    }).toList();

    return response.copyWith(todos: filtered);
  }

  /// Returns cached summary counts for the current user's todos.
  Future<TodoStats> getStats(Session session) async {
    final userId = _requireUserId(session);
    final cacheKey = _statsCacheKey(userId);

    final cached = await session.caches.global.get<TodoStats>(cacheKey);
    if (cached != null) {
      return cached.copyWith(
        fromCache: true,
        cacheSource: _activeCacheBackend(session),
      );
    }

    final rows = await Todo.db.find(
      session,
      where: (t) => t.userId.equals(userId),
    );

    final completed = rows.where((t) => t.isCompleted).length;
    final highPriority = rows
        .where((t) => !t.isCompleted && t.priority == TodoPriority.high)
        .length;

    final stats = TodoStats(
      total: rows.length,
      completed: completed,
      active: rows.length - completed,
      highPriority: highPriority,
      fromCache: false,
      cacheSource: 'database',
    );

    await session.caches.global.put(
      cacheKey,
      stats,
      lifetime: _cacheLifetime,
    );
    return stats;
  }

  /// Creates a new todo for the authenticated user and invalidates user caches.
  Future<Todo> createTodo(
    Session session, {
    required String title,
    String? description,
    TodoPriority priority = TodoPriority.medium,
    DateTime? dueDate,
  }) async {
    final userId = _requireUserId(session);
    final cleanTitle = _validateTitle(title);
    final cleanDescription = _validateDescription(description);
    final now = DateTime.now().toUtc();

    final todo = Todo(
      userId: userId,
      title: cleanTitle,
      description: cleanDescription,
      isCompleted: false,
      priority: priority,
      dueDate: dueDate?.toUtc(),
      createdAt: now,
      updatedAt: now,
    );

    final created = await Todo.db.insertRow(session, todo);
    await _invalidateUserCaches(session, userId);
    return created;
  }

  /// Updates an existing todo owned by the authenticated user.
  /// Returns `null` if the todo does not exist or belongs to another user.
  Future<Todo?> updateTodo(
    Session session, {
    required int id,
    required String title,
    String? description,
    TodoPriority priority = TodoPriority.medium,
    bool? isCompleted,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async {
    final userId = _requireUserId(session);
    final existing = await Todo.db.findById(session, id);
    if (existing == null || existing.userId != userId) {
      return null;
    }

    final cleanTitle = _validateTitle(title);
    final cleanDescription = _validateDescription(description);

    final updated = existing.copyWith(
      title: cleanTitle,
      description: cleanDescription,
      priority: priority,
      isCompleted: isCompleted ?? existing.isCompleted,
      dueDate: clearDueDate ? null : (dueDate?.toUtc() ?? existing.dueDate),
      updatedAt: DateTime.now().toUtc(),
    );

    final saved = await Todo.db.updateRow(session, updated);
    await _invalidateUserCaches(session, userId);
    return saved;
  }

  /// Toggles the completion state of a todo owned by the authenticated user.
  /// Returns `null` if the todo does not exist or belongs to another user.
  Future<Todo?> toggleTodo(Session session, int id) async {
    final userId = _requireUserId(session);
    final existing = await Todo.db.findById(session, id);
    if (existing == null || existing.userId != userId) {
      return null;
    }

    final updated = existing.copyWith(
      isCompleted: !existing.isCompleted,
      updatedAt: DateTime.now().toUtc(),
    );

    final saved = await Todo.db.updateRow(session, updated);
    await _invalidateUserCaches(session, userId);
    return saved;
  }

  /// Deletes a todo owned by the authenticated user.
  /// Returns `true` if a row was deleted.
  Future<bool> deleteTodo(Session session, int id) async {
    final userId = _requireUserId(session);
    final existing = await Todo.db.findById(session, id);
    if (existing == null || existing.userId != userId) {
      return false;
    }

    await Todo.db.deleteRow(session, existing);
    await _invalidateUserCaches(session, userId);
    return true;
  }

  /// Deletes all completed todos for the authenticated user and returns the
  /// number of removed items.
  Future<int> clearCompleted(Session session) async {
    final userId = _requireUserId(session);
    final deleted = await Todo.db.deleteWhere(
      session,
      where: (t) => t.userId.equals(userId) & t.isCompleted.equals(true),
    );
    await _invalidateUserCaches(session, userId);
    return deleted.length;
  }

  /// Explicitly invalidates the authenticated user's cached todos and stats.
  Future<void> invalidateCache(Session session) async {
    final userId = _requireUserId(session);
    await _invalidateUserCaches(session, userId);
  }

  String _validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title cannot be empty.');
    }
    if (trimmed.length > _maxTitleLength) {
      throw ArgumentError.value(
        title,
        'title',
        'Title cannot exceed $_maxTitleLength characters.',
      );
    }
    return trimmed;
  }

  String? _validateDescription(String? description) {
    if (description == null) return null;
    final trimmed = description.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length > _maxDescriptionLength) {
      throw ArgumentError.value(
        description,
        'description',
        'Description cannot exceed $_maxDescriptionLength characters.',
      );
    }
    return trimmed;
  }
}
