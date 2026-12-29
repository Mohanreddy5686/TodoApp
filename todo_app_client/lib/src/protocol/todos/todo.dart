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
import '../todos/todo_priority.dart' as _iuwb4bij;

/// A user-owned todo item stored in PostgreSQL.
abstract class Todo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Todo._({
    this.id,
    required this.userId,
    required this.title,
    this.description,
    bool? isCompleted,
    _iuwb4bij.TodoPriority? priority,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  }) : isCompleted = isCompleted ?? false,
       priority = priority ?? _iuwb4bij.TodoPriority.medium;

  factory Todo({
    int? id,
    required _isc.UuidValue userId,
    required String title,
    String? description,
    bool? isCompleted,
    _iuwb4bij.TodoPriority? priority,
    DateTime? dueDate,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TodoImpl;

  factory Todo.fromJson(Map<String, dynamic> jsonSerialization) {
    return Todo(
      id: jsonSerialization['id'] as int?,
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String?,
      isCompleted: jsonSerialization['isCompleted'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isCompleted']),
      priority: jsonSerialization['priority'] == null
          ? null
          : _iuwb4bij.TodoPriority.fromJson(
              (jsonSerialization['priority'] as String),
            ),
      dueDate: jsonSerialization['dueDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueDate']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The authenticated owner's user ID.
  _isc.UuidValue userId;

  /// Short title describing the task.
  String title;

  /// Optional longer notes for the task.
  String? description;

  /// Whether the task has been completed.
  bool isCompleted;

  /// Task priority level.
  _iuwb4bij.TodoPriority priority;

  /// Optional due date in UTC.
  DateTime? dueDate;

  /// Creation timestamp in UTC.
  DateTime createdAt;

  /// Last modification timestamp in UTC.
  DateTime updatedAt;

  /// Returns a shallow copy of this [Todo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Todo copyWith({
    int? id,
    _isc.UuidValue? userId,
    String? title,
    String? description,
    bool? isCompleted,
    _iuwb4bij.TodoPriority? priority,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Todo',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'title': title,
      if (description != null) 'description': description,
      'isCompleted': isCompleted,
      'priority': priority.toJson(),
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Todo',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'title': title,
      if (description != null) 'description': description,
      'isCompleted': isCompleted,
      'priority': priority.toJson(),
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TodoImpl extends Todo {
  _TodoImpl({
    int? id,
    required _isc.UuidValue userId,
    required String title,
    String? description,
    bool? isCompleted,
    _iuwb4bij.TodoPriority? priority,
    DateTime? dueDate,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         userId: userId,
         title: title,
         description: description,
         isCompleted: isCompleted,
         priority: priority,
         dueDate: dueDate,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Todo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Todo copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? userId,
    String? title,
    Object? description = _Undefined,
    bool? isCompleted,
    _iuwb4bij.TodoPriority? priority,
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Todo(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description is String? ? description : this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      dueDate: dueDate is _isc.UndefinedSentinel ? this.dueDate : dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
