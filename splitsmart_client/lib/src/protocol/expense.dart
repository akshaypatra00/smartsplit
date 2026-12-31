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

abstract class Expense implements _i1.SerializableModel {
  Expense._({
    this.id,
    required this.groupId,
    required this.paidByUserId,
    required this.title,
    required this.amount,
    required this.category,
    required this.splitType,
    required this.splitJson,
    this.status,
    this.notificationsSent,
    this.receiptUrl,
    this.notes,
    required this.createdAt,
  });

  factory Expense({
    int? id,
    required int groupId,
    required int paidByUserId,
    required String title,
    required double amount,
    required String category,
    required String splitType,
    required String splitJson,
    String? status,
    bool? notificationsSent,
    String? receiptUrl,
    String? notes,
    required DateTime createdAt,
  }) = _ExpenseImpl;

  factory Expense.fromJson(Map<String, dynamic> jsonSerialization) {
    return Expense(
      id: jsonSerialization['id'] as int?,
      groupId: jsonSerialization['groupId'] as int,
      paidByUserId: jsonSerialization['paidByUserId'] as int,
      title: jsonSerialization['title'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      category: jsonSerialization['category'] as String,
      splitType: jsonSerialization['splitType'] as String,
      splitJson: jsonSerialization['splitJson'] as String,
      status: jsonSerialization['status'] as String?,
      notificationsSent: jsonSerialization['notificationsSent'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['notificationsSent'],
            ),
      receiptUrl: jsonSerialization['receiptUrl'] as String?,
      notes: jsonSerialization['notes'] as String?,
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

  int paidByUserId;

  String title;

  double amount;

  String category;

  String splitType;

  String splitJson;

  String? status;

  bool? notificationsSent;

  String? receiptUrl;

  String? notes;

  DateTime createdAt;

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Expense copyWith({
    int? id,
    int? groupId,
    int? paidByUserId,
    String? title,
    double? amount,
    String? category,
    String? splitType,
    String? splitJson,
    String? status,
    bool? notificationsSent,
    String? receiptUrl,
    String? notes,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id,
      'groupId': groupId,
      'paidByUserId': paidByUserId,
      'title': title,
      'amount': amount,
      'category': category,
      'splitType': splitType,
      'splitJson': splitJson,
      if (status != null) 'status': status,
      if (notificationsSent != null) 'notificationsSent': notificationsSent,
      if (receiptUrl != null) 'receiptUrl': receiptUrl,
      if (notes != null) 'notes': notes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseImpl extends Expense {
  _ExpenseImpl({
    int? id,
    required int groupId,
    required int paidByUserId,
    required String title,
    required double amount,
    required String category,
    required String splitType,
    required String splitJson,
    String? status,
    bool? notificationsSent,
    String? receiptUrl,
    String? notes,
    required DateTime createdAt,
  }) : super._(
         id: id,
         groupId: groupId,
         paidByUserId: paidByUserId,
         title: title,
         amount: amount,
         category: category,
         splitType: splitType,
         splitJson: splitJson,
         status: status,
         notificationsSent: notificationsSent,
         receiptUrl: receiptUrl,
         notes: notes,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Expense copyWith({
    Object? id = _Undefined,
    int? groupId,
    int? paidByUserId,
    String? title,
    double? amount,
    String? category,
    String? splitType,
    String? splitJson,
    Object? status = _Undefined,
    Object? notificationsSent = _Undefined,
    Object? receiptUrl = _Undefined,
    Object? notes = _Undefined,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id is int? ? id : this.id,
      groupId: groupId ?? this.groupId,
      paidByUserId: paidByUserId ?? this.paidByUserId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      splitType: splitType ?? this.splitType,
      splitJson: splitJson ?? this.splitJson,
      status: status is String? ? status : this.status,
      notificationsSent: notificationsSent is bool?
          ? notificationsSent
          : this.notificationsSent,
      receiptUrl: receiptUrl is String? ? receiptUrl : this.receiptUrl,
      notes: notes is String? ? notes : this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
