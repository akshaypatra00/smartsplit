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
import 'package:serverpod/serverpod.dart' as _i1;

abstract class GroupUpdateEvent
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GroupUpdateEvent._({
    required this.groupId,
    required this.eventType,
    required this.message,
    required this.timestamp,
  });

  factory GroupUpdateEvent({
    required int groupId,
    required String eventType,
    required String message,
    required DateTime timestamp,
  }) = _GroupUpdateEventImpl;

  factory GroupUpdateEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return GroupUpdateEvent(
      groupId: jsonSerialization['groupId'] as int,
      eventType: jsonSerialization['eventType'] as String,
      message: jsonSerialization['message'] as String,
      timestamp: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  int groupId;

  String eventType;

  String message;

  DateTime timestamp;

  /// Returns a shallow copy of this [GroupUpdateEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GroupUpdateEvent copyWith({
    int? groupId,
    String? eventType,
    String? message,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GroupUpdateEvent',
      'groupId': groupId,
      'eventType': eventType,
      'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GroupUpdateEvent',
      'groupId': groupId,
      'eventType': eventType,
      'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GroupUpdateEventImpl extends GroupUpdateEvent {
  _GroupUpdateEventImpl({
    required int groupId,
    required String eventType,
    required String message,
    required DateTime timestamp,
  }) : super._(
         groupId: groupId,
         eventType: eventType,
         message: message,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [GroupUpdateEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GroupUpdateEvent copyWith({
    int? groupId,
    String? eventType,
    String? message,
    DateTime? timestamp,
  }) {
    return GroupUpdateEvent(
      groupId: groupId ?? this.groupId,
      eventType: eventType ?? this.eventType,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
