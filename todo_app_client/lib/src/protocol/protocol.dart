/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'todos/todo.dart' as _ixxsgvk5;
import 'todos/todo_list_response.dart' as _irs13lvm;
import 'todos/todo_priority.dart' as _iux6ro7o;
import 'todos/todo_stats.dart' as _idzdyhq7;
export 'greetings/greeting.dart';
export 'todos/todo.dart';
export 'todos/todo_list_response.dart';
export 'todos/todo_priority.dart';
export 'todos/todo_stats.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ixxsgvk5.Todo>,
          _isc.getType<_irs13lvm.TodoListResponse>,
          _isc.getType<_iux6ro7o.TodoPriority>,
          _isc.getType<_idzdyhq7.TodoStats>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ixxsgvk5.Todo?>,
          _isc.getType<_irs13lvm.TodoListResponse?>,
          _isc.getType<_iux6ro7o.TodoPriority?>,
          _isc.getType<_idzdyhq7.TodoStats?>,
          _isc.getType<List<_ixxsgvk5.Todo>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'Todo',
          'TodoListResponse',
          'TodoPriority',
          'TodoStats',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ixxsgvk5.Todo) {
      return _ixxsgvk5.Todo.fromJson(data) as T;
    }
    if (t == _irs13lvm.TodoListResponse) {
      return _irs13lvm.TodoListResponse.fromJson(data) as T;
    }
    if (t == _iux6ro7o.TodoPriority) {
      return _iux6ro7o.TodoPriority.fromJson(data) as T;
    }
    if (t == _idzdyhq7.TodoStats) {
      return _idzdyhq7.TodoStats.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixxsgvk5.Todo?>()) {
      return (data != null ? _ixxsgvk5.Todo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irs13lvm.TodoListResponse?>()) {
      return (data != null ? _irs13lvm.TodoListResponse.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iux6ro7o.TodoPriority?>()) {
      return (data != null ? _iux6ro7o.TodoPriority.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idzdyhq7.TodoStats?>()) {
      return (data != null ? _idzdyhq7.TodoStats.fromJson(data) : null) as T;
    }
    if (t == List<_ixxsgvk5.Todo>) {
      return (data as List).map((e) => deserialize<_ixxsgvk5.Todo>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _ixxsgvk5.Todo => 'Todo',
      _irs13lvm.TodoListResponse => 'TodoListResponse',
      _iux6ro7o.TodoPriority => 'TodoPriority',
      _idzdyhq7.TodoStats => 'TodoStats',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('todo_app.', '');
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ixxsgvk5.Todo():
        return 'Todo';
      case _irs13lvm.TodoListResponse():
        return 'TodoListResponse';
      case _iux6ro7o.TodoPriority():
        return 'TodoPriority';
      case _idzdyhq7.TodoStats():
        return 'TodoStats';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Todo') {
      return deserialize<_ixxsgvk5.Todo>(data['data']);
    }
    if (dataClassName == 'TodoListResponse') {
      return deserialize<_irs13lvm.TodoListResponse>(data['data']);
    }
    if (dataClassName == 'TodoPriority') {
      return deserialize<_iux6ro7o.TodoPriority>(data['data']);
    }
    if (dataClassName == 'TodoStats') {
      return deserialize<_idzdyhq7.TodoStats>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('todo_app', this);
    _iacc.Protocol().registerHostProtocol('todo_app', this);
  }

  @override
  String getModuleName() => 'todo_app';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
