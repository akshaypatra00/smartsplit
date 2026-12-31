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

abstract class SimplifiedDebt
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SimplifiedDebt._({
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.toUserName,
    required this.amount,
  });

  factory SimplifiedDebt({
    required int fromUserId,
    required String fromUserName,
    required int toUserId,
    required String toUserName,
    required double amount,
  }) = _SimplifiedDebtImpl;

  factory SimplifiedDebt.fromJson(Map<String, dynamic> jsonSerialization) {
    return SimplifiedDebt(
      fromUserId: jsonSerialization['fromUserId'] as int,
      fromUserName: jsonSerialization['fromUserName'] as String,
      toUserId: jsonSerialization['toUserId'] as int,
      toUserName: jsonSerialization['toUserName'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
    );
  }

  int fromUserId;

  String fromUserName;

  int toUserId;

  String toUserName;

  double amount;

  /// Returns a shallow copy of this [SimplifiedDebt]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SimplifiedDebt copyWith({
    int? fromUserId,
    String? fromUserName,
    int? toUserId,
    String? toUserName,
    double? amount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SimplifiedDebt',
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'toUserId': toUserId,
      'toUserName': toUserName,
      'amount': amount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SimplifiedDebt',
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'toUserId': toUserId,
      'toUserName': toUserName,
      'amount': amount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _SimplifiedDebtImpl extends SimplifiedDebt {
  _SimplifiedDebtImpl({
    required int fromUserId,
    required String fromUserName,
    required int toUserId,
    required String toUserName,
    required double amount,
  }) : super._(
         fromUserId: fromUserId,
         fromUserName: fromUserName,
         toUserId: toUserId,
         toUserName: toUserName,
         amount: amount,
       );

  /// Returns a shallow copy of this [SimplifiedDebt]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SimplifiedDebt copyWith({
    int? fromUserId,
    String? fromUserName,
    int? toUserId,
    String? toUserName,
    double? amount,
  }) {
    return SimplifiedDebt(
      fromUserId: fromUserId ?? this.fromUserId,
      fromUserName: fromUserName ?? this.fromUserName,
      toUserId: toUserId ?? this.toUserId,
      toUserName: toUserName ?? this.toUserName,
      amount: amount ?? this.amount,
    );
  }
}
