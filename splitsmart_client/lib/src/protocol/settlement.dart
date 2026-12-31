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

abstract class Settlement implements _i1.SerializableModel {
  Settlement._({
    this.id,
    required this.groupId,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    required this.method,
    required this.createdAt,
  });

  factory Settlement({
    int? id,
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
    required String method,
    required DateTime createdAt,
  }) = _SettlementImpl;

  factory Settlement.fromJson(Map<String, dynamic> jsonSerialization) {
    return Settlement(
      id: jsonSerialization['id'] as int?,
      groupId: jsonSerialization['groupId'] as int,
      fromUserId: jsonSerialization['fromUserId'] as int,
      toUserId: jsonSerialization['toUserId'] as int,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      method: jsonSerialization['method'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int groupId;

  int fromUserId;

  int toUserId;

  double amount;

  String method;

  DateTime createdAt;

  /// Returns a shallow copy of this [Settlement]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Settlement copyWith({
    int? id,
    int? groupId,
    int? fromUserId,
    int? toUserId,
    double? amount,
    String? method,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Settlement',
      if (id != null) 'id': id,
      'groupId': groupId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
      'method': method,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettlementImpl extends Settlement {
  _SettlementImpl({
    int? id,
    required int groupId,
    required int fromUserId,
    required int toUserId,
    required double amount,
    required String method,
    required DateTime createdAt,
  }) : super._(
         id: id,
         groupId: groupId,
         fromUserId: fromUserId,
         toUserId: toUserId,
         amount: amount,
         method: method,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Settlement]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Settlement copyWith({
    Object? id = _Undefined,
    int? groupId,
    int? fromUserId,
    int? toUserId,
    double? amount,
    String? method,
    DateTime? createdAt,
  }) {
    return Settlement(
      id: id is int? ? id : this.id,
      groupId: groupId ?? this.groupId,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
