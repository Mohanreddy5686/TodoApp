/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:todo_app_client/src/protocol/protocol.dart' as _it53wecs;
import '../todos/todo.dart' as _ifsxcenw;

/// Cacheable list response returned by the todo endpoint.
abstract class TodoListResponse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TodoListResponse._({
    required this.todos,
    required this.fromCache,
    required this.cachedAt,
    required this.cacheSource,
  });

  factory TodoListResponse({
    required List<_ifsxcenw.Todo> todos,
    required bool fromCache,
    required DateTime cachedAt,
    required String cacheSource,
  }) = _TodoListResponseImpl;

  factory TodoListResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return TodoListResponse(
      todos: _it53wecs.Protocol().deserialize<List<_ifsxcenw.Todo>>(
        jsonSerialization['todos'],
      ),
      fromCache: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['fromCache'],
      ),
      cachedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['cachedAt'],
      ),
      cacheSource: jsonSerialization['cacheSource'] as String,
    );
  }

  /// Todos matching the request filters.
  List<_ifsxcenw.Todo> todos;

  /// Whether this response was served from the cache.
  bool fromCache;

  /// Timestamp when the cached snapshot was computed.
  DateTime cachedAt;

  /// Data source identifier: redis, memory, or database.
  String cacheSource;

  /// Returns a shallow copy of this [TodoListResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TodoListResponse copyWith({
    List<_ifsxcenw.Todo>? todos,
    bool? fromCache,
    DateTime? cachedAt,
    String? cacheSource,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TodoListResponse',
      'todos': todos.toJson(valueToJson: (v) => v.toJson()),
      'fromCache': fromCache,
      'cachedAt': cachedAt.toJson(),
      'cacheSource': cacheSource,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TodoListResponse',
      'todos': todos.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'fromCache': fromCache,
      'cachedAt': cachedAt.toJson(),
      'cacheSource': cacheSource,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TodoListResponseImpl extends TodoListResponse {
  _TodoListResponseImpl({
    required List<_ifsxcenw.Todo> todos,
    required bool fromCache,
    required DateTime cachedAt,
    required String cacheSource,
  }) : super._(
         todos: todos,
         fromCache: fromCache,
         cachedAt: cachedAt,
         cacheSource: cacheSource,
       );

  /// Returns a shallow copy of this [TodoListResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TodoListResponse copyWith({
    List<_ifsxcenw.Todo>? todos,
    bool? fromCache,
    DateTime? cachedAt,
    String? cacheSource,
  }) {
    return TodoListResponse(
      todos: todos ?? this.todos.map((e0) => e0.copyWith()).toList(),
      fromCache: fromCache ?? this.fromCache,
      cachedAt: cachedAt ?? this.cachedAt,
      cacheSource: cacheSource ?? this.cacheSource,
    );
  }
}
