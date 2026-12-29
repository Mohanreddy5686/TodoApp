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

/// Cacheable summary statistics for a user's todos.
abstract class TodoStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TodoStats._({
    required this.total,
    required this.completed,
    required this.active,
    required this.highPriority,
    required this.fromCache,
    required this.cacheSource,
  });

  factory TodoStats({
    required int total,
    required int completed,
    required int active,
    required int highPriority,
    required bool fromCache,
    required String cacheSource,
  }) = _TodoStatsImpl;

  factory TodoStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return TodoStats(
      total: jsonSerialization['total'] as int,
      completed: jsonSerialization['completed'] as int,
      active: jsonSerialization['active'] as int,
      highPriority: jsonSerialization['highPriority'] as int,
      fromCache: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['fromCache'],
      ),
      cacheSource: jsonSerialization['cacheSource'] as String,
    );
  }

  int total;

  int completed;

  int active;

  int highPriority;

  bool fromCache;

  String cacheSource;

  /// Returns a shallow copy of this [TodoStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TodoStats copyWith({
    int? total,
    int? completed,
    int? active,
    int? highPriority,
    bool? fromCache,
    String? cacheSource,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TodoStats',
      'total': total,
      'completed': completed,
      'active': active,
      'highPriority': highPriority,
      'fromCache': fromCache,
      'cacheSource': cacheSource,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TodoStats',
      'total': total,
      'completed': completed,
      'active': active,
      'highPriority': highPriority,
      'fromCache': fromCache,
      'cacheSource': cacheSource,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TodoStatsImpl extends TodoStats {
  _TodoStatsImpl({
    required int total,
    required int completed,
    required int active,
    required int highPriority,
    required bool fromCache,
    required String cacheSource,
  }) : super._(
         total: total,
         completed: completed,
         active: active,
         highPriority: highPriority,
         fromCache: fromCache,
         cacheSource: cacheSource,
       );

  /// Returns a shallow copy of this [TodoStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TodoStats copyWith({
    int? total,
    int? completed,
    int? active,
    int? highPriority,
    bool? fromCache,
    String? cacheSource,
  }) {
    return TodoStats(
      total: total ?? this.total,
      completed: completed ?? this.completed,
      active: active ?? this.active,
      highPriority: highPriority ?? this.highPriority,
      fromCache: fromCache ?? this.fromCache,
      cacheSource: cacheSource ?? this.cacheSource,
    );
  }
}
