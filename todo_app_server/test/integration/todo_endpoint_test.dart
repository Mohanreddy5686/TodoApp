import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';
import 'package:todo_app_server/src/generated/protocol.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Todo endpoint', (sessionBuilder, endpoints) {
    final aliceId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000001',
    );
    final bobId = UuidValue.fromString('00000000-0000-4000-8000-000000000002');

    TestSessionBuilder asUser(UuidValue userId) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        userId.uuid,
        <Scope>{},
      ),
    );

    test('rejects unauthenticated access to getTodos', () async {
      await expectLater(
        () => endpoints.todo.getTodos(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('supports CRUD, ownership isolation, and caching', () async {
      final alice = asUser(aliceId);
      final bob = asUser(bobId);

      // Initial fetch should miss cache and populate it.
      final initial = await endpoints.todo.getTodos(alice);
      expect(initial.todos, isEmpty);
      expect(initial.fromCache, isFalse);

      // Immediate second fetch should hit cache.
      final cachedEmpty = await endpoints.todo.getTodos(alice);
      expect(cachedEmpty.fromCache, isTrue);

      // Creating a todo invalidates cache.
      final created = await endpoints.todo.createTodo(
        alice,
        title: 'Buy milk',
        description: 'Whole milk',
        priority: TodoPriority.high,
      );
      expect(created.id, isNotNull);
      expect(created.userId, aliceId);
      expect(created.isCompleted, isFalse);

      final afterCreate = await endpoints.todo.getTodos(alice);
      expect(afterCreate.fromCache, isFalse);
      expect(afterCreate.todos, hasLength(1));
      expect(afterCreate.todos.first.title, 'Buy milk');

      // Second read after create hits cache.
      final afterCreateCached = await endpoints.todo.getTodos(alice);
      expect(afterCreateCached.fromCache, isTrue);
      expect(afterCreateCached.todos, hasLength(1));

      // Bob cannot see, toggle, update, or delete Alice's todo.
      final bobList = await endpoints.todo.getTodos(bob);
      expect(bobList.todos, isEmpty);
      expect(await endpoints.todo.toggleTodo(bob, created.id!), isNull);
      expect(
        await endpoints.todo.updateTodo(
          bob,
          id: created.id!,
          title: 'Hacked',
          priority: TodoPriority.high,
          clearDueDate: false,
        ),
        isNull,
      );
      expect(await endpoints.todo.deleteTodo(bob, created.id!), isFalse);

      // Stats reflect Alice's todo and cache on repeat calls.
      final stats1 = await endpoints.todo.getStats(alice);
      expect(stats1.fromCache, isFalse);
      expect(stats1.total, 1);
      expect(stats1.active, 1);
      expect(stats1.completed, 0);
      expect(stats1.highPriority, 1);

      final stats2 = await endpoints.todo.getStats(alice);
      expect(stats2.fromCache, isTrue);

      // Explicit cache invalidation forces DB fetch.
      await endpoints.todo.invalidateCache(alice);
      final afterInvalidate = await endpoints.todo.getTodos(alice);
      expect(afterInvalidate.fromCache, isFalse);

      // Toggle & update & filter & search.
      final toggled = await endpoints.todo.toggleTodo(alice, created.id!);
      expect(toggled?.isCompleted, isTrue);

      final updated = await endpoints.todo.updateTodo(
        alice,
        id: created.id!,
        title: 'Buy oat milk',
        description: 'Unsweetened',
        priority: TodoPriority.low,
        clearDueDate: false,
      );
      expect(updated?.title, 'Buy oat milk');
      expect(updated?.priority, TodoPriority.low);

      final completedOnly = await endpoints.todo.getTodos(
        alice,
        isCompleted: true,
        search: 'oat',
      );
      expect(completedOnly.todos, hasLength(1));

      final activeOnly = await endpoints.todo.getTodos(
        alice,
        isCompleted: false,
      );
      expect(activeOnly.todos, isEmpty);

      // Clear completed removes it.
      final cleared = await endpoints.todo.clearCompleted(alice);
      expect(cleared, 1);

      final finalTodos = await endpoints.todo.getTodos(alice);
      expect(finalTodos.todos, isEmpty);
    });

    test('validates empty titles', () async {
      final alice = asUser(aliceId);
      await expectLater(
        () => endpoints.todo.createTodo(
          alice,
          title: '   ',
          priority: TodoPriority.medium,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
