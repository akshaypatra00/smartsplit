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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'app_user_record.dart' as _i2;
import 'auth_response.dart' as _i3;
import 'chat_message.dart' as _i4;
import 'email_otp.dart' as _i5;
import 'expense.dart' as _i6;
import 'group.dart' as _i7;
import 'group_member.dart' as _i8;
import 'group_update_event.dart' as _i9;
import 'member_balance.dart' as _i10;
import 'settlement.dart' as _i11;
import 'simplified_debt.dart' as _i12;
import 'package:splitsmart_client/src/protocol/chat_message.dart' as _i13;
import 'package:splitsmart_client/src/protocol/expense.dart' as _i14;
import 'package:splitsmart_client/src/protocol/group.dart' as _i15;
import 'package:splitsmart_client/src/protocol/group_member.dart' as _i16;
import 'package:splitsmart_client/src/protocol/member_balance.dart' as _i17;
import 'package:splitsmart_client/src/protocol/simplified_debt.dart' as _i18;
import 'package:splitsmart_client/src/protocol/settlement.dart' as _i19;
export 'app_user_record.dart';
export 'auth_response.dart';
export 'chat_message.dart';
export 'email_otp.dart';
export 'expense.dart';
export 'group.dart';
export 'group_member.dart';
export 'group_update_event.dart';
export 'member_balance.dart';
export 'settlement.dart';
export 'simplified_debt.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AppUserRecord) {
      return _i2.AppUserRecord.fromJson(data) as T;
    }
    if (t == _i3.AuthResponse) {
      return _i3.AuthResponse.fromJson(data) as T;
    }
    if (t == _i4.ChatMessage) {
      return _i4.ChatMessage.fromJson(data) as T;
    }
    if (t == _i5.EmailOtp) {
      return _i5.EmailOtp.fromJson(data) as T;
    }
    if (t == _i6.Expense) {
      return _i6.Expense.fromJson(data) as T;
    }
    if (t == _i7.Group) {
      return _i7.Group.fromJson(data) as T;
    }
    if (t == _i8.GroupMember) {
      return _i8.GroupMember.fromJson(data) as T;
    }
    if (t == _i9.GroupUpdateEvent) {
      return _i9.GroupUpdateEvent.fromJson(data) as T;
    }
    if (t == _i10.MemberBalance) {
      return _i10.MemberBalance.fromJson(data) as T;
    }
    if (t == _i11.Settlement) {
      return _i11.Settlement.fromJson(data) as T;
    }
    if (t == _i12.SimplifiedDebt) {
      return _i12.SimplifiedDebt.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AppUserRecord?>()) {
      return (data != null ? _i2.AppUserRecord.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.AuthResponse?>()) {
      return (data != null ? _i3.AuthResponse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.ChatMessage?>()) {
      return (data != null ? _i4.ChatMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.EmailOtp?>()) {
      return (data != null ? _i5.EmailOtp.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.Expense?>()) {
      return (data != null ? _i6.Expense.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.Group?>()) {
      return (data != null ? _i7.Group.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.GroupMember?>()) {
      return (data != null ? _i8.GroupMember.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.GroupUpdateEvent?>()) {
      return (data != null ? _i9.GroupUpdateEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.MemberBalance?>()) {
      return (data != null ? _i10.MemberBalance.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.Settlement?>()) {
      return (data != null ? _i11.Settlement.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.SimplifiedDebt?>()) {
      return (data != null ? _i12.SimplifiedDebt.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i13.ChatMessage>) {
      return (data as List)
              .map((e) => deserialize<_i13.ChatMessage>(e))
              .toList()
          as T;
    }
    if (t == Map<int, double>) {
      return Map.fromEntries(
            (data as List).map(
              (e) => MapEntry(
                deserialize<int>(e['k']),
                deserialize<double>(e['v']),
              ),
            ),
          )
          as T;
    }
    if (t == List<_i14.Expense>) {
      return (data as List).map((e) => deserialize<_i14.Expense>(e)).toList()
          as T;
    }
    if (t == List<_i15.Group>) {
      return (data as List).map((e) => deserialize<_i15.Group>(e)).toList()
          as T;
    }
    if (t == List<_i16.GroupMember>) {
      return (data as List)
              .map((e) => deserialize<_i16.GroupMember>(e))
              .toList()
          as T;
    }
    if (t == List<_i17.MemberBalance>) {
      return (data as List)
              .map((e) => deserialize<_i17.MemberBalance>(e))
              .toList()
          as T;
    }
    if (t == List<_i18.SimplifiedDebt>) {
      return (data as List)
              .map((e) => deserialize<_i18.SimplifiedDebt>(e))
              .toList()
          as T;
    }
    if (t == List<_i19.Settlement>) {
      return (data as List).map((e) => deserialize<_i19.Settlement>(e)).toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AppUserRecord => 'AppUserRecord',
      _i3.AuthResponse => 'AuthResponse',
      _i4.ChatMessage => 'ChatMessage',
      _i5.EmailOtp => 'EmailOtp',
      _i6.Expense => 'Expense',
      _i7.Group => 'Group',
      _i8.GroupMember => 'GroupMember',
      _i9.GroupUpdateEvent => 'GroupUpdateEvent',
      _i10.MemberBalance => 'MemberBalance',
      _i11.Settlement => 'Settlement',
      _i12.SimplifiedDebt => 'SimplifiedDebt',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('splitsmart.', '');
    }

    switch (data) {
      case _i2.AppUserRecord():
        return 'AppUserRecord';
      case _i3.AuthResponse():
        return 'AuthResponse';
      case _i4.ChatMessage():
        return 'ChatMessage';
      case _i5.EmailOtp():
        return 'EmailOtp';
      case _i6.Expense():
        return 'Expense';
      case _i7.Group():
        return 'Group';
      case _i8.GroupMember():
        return 'GroupMember';
      case _i9.GroupUpdateEvent():
        return 'GroupUpdateEvent';
      case _i10.MemberBalance():
        return 'MemberBalance';
      case _i11.Settlement():
        return 'Settlement';
      case _i12.SimplifiedDebt():
        return 'SimplifiedDebt';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AppUserRecord') {
      return deserialize<_i2.AppUserRecord>(data['data']);
    }
    if (dataClassName == 'AuthResponse') {
      return deserialize<_i3.AuthResponse>(data['data']);
    }
    if (dataClassName == 'ChatMessage') {
      return deserialize<_i4.ChatMessage>(data['data']);
    }
    if (dataClassName == 'EmailOtp') {
      return deserialize<_i5.EmailOtp>(data['data']);
    }
    if (dataClassName == 'Expense') {
      return deserialize<_i6.Expense>(data['data']);
    }
    if (dataClassName == 'Group') {
      return deserialize<_i7.Group>(data['data']);
    }
    if (dataClassName == 'GroupMember') {
      return deserialize<_i8.GroupMember>(data['data']);
    }
    if (dataClassName == 'GroupUpdateEvent') {
      return deserialize<_i9.GroupUpdateEvent>(data['data']);
    }
    if (dataClassName == 'MemberBalance') {
      return deserialize<_i10.MemberBalance>(data['data']);
    }
    if (dataClassName == 'Settlement') {
      return deserialize<_i11.Settlement>(data['data']);
    }
    if (dataClassName == 'SimplifiedDebt') {
      return deserialize<_i12.SimplifiedDebt>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }

  /// Maps container types (like [List], [Map], [Set]) containing
  /// [Record]s or non-String-keyed [Map]s to their JSON representation.
  ///
  /// It should not be called for [SerializableModel] types. These
  /// handle the "[Record] in container" mapping internally already.
  ///
  /// It is only supposed to be called from generated protocol code.
  ///
  /// Returns either a `List<dynamic>` (for List, Sets, and Maps with
  /// non-String keys) or a `Map<String, dynamic>` in case the input was
  /// a `Map<String, …>`.
  Object? mapContainerToJson(Object obj) {
    if (obj is! Iterable && obj is! Map) {
      throw ArgumentError.value(
        obj,
        'obj',
        'The object to serialize should be of type List, Map, or Set',
      );
    }

    dynamic mapIfNeeded(Object? obj) {
      return switch (obj) {
        Record record => mapRecordToJson(record),
        Iterable iterable => mapContainerToJson(iterable),
        Map map => mapContainerToJson(map),
        Object? value => value,
      };
    }

    switch (obj) {
      case Map<String, dynamic>():
        return {
          for (var entry in obj.entries) entry.key: mapIfNeeded(entry.value),
        };
      case Map():
        return [
          for (var entry in obj.entries)
            {
              'k': mapIfNeeded(entry.key),
              'v': mapIfNeeded(entry.value),
            },
        ];

      case Iterable():
        return [
          for (var e in obj) mapIfNeeded(e),
        ];
    }

    return obj;
  }
}
