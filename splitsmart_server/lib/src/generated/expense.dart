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

abstract class Expense
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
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

  static final t = ExpenseTable();

  static const db = ExpenseRepository._();

  @override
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

  @override
  _i1.Table<int?> get table => t;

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
  Map<String, dynamic> toJsonForProtocol() {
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

  static ExpenseInclude include() {
    return ExpenseInclude._();
  }

  static ExpenseIncludeList includeList({
    _i1.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ExpenseTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ExpenseTable>? orderByList,
    ExpenseInclude? include,
  }) {
    return ExpenseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Expense.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Expense.t),
      include: include,
    );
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

class ExpenseUpdateTable extends _i1.UpdateTable<ExpenseTable> {
  ExpenseUpdateTable(super.table);

  _i1.ColumnValue<int, int> groupId(int value) => _i1.ColumnValue(
    table.groupId,
    value,
  );

  _i1.ColumnValue<int, int> paidByUserId(int value) => _i1.ColumnValue(
    table.paidByUserId,
    value,
  );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<double, double> amount(double value) => _i1.ColumnValue(
    table.amount,
    value,
  );

  _i1.ColumnValue<String, String> category(String value) => _i1.ColumnValue(
    table.category,
    value,
  );

  _i1.ColumnValue<String, String> splitType(String value) => _i1.ColumnValue(
    table.splitType,
    value,
  );

  _i1.ColumnValue<String, String> splitJson(String value) => _i1.ColumnValue(
    table.splitJson,
    value,
  );

  _i1.ColumnValue<String, String> status(String? value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<bool, bool> notificationsSent(bool? value) => _i1.ColumnValue(
    table.notificationsSent,
    value,
  );

  _i1.ColumnValue<String, String> receiptUrl(String? value) => _i1.ColumnValue(
    table.receiptUrl,
    value,
  );

  _i1.ColumnValue<String, String> notes(String? value) => _i1.ColumnValue(
    table.notes,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class ExpenseTable extends _i1.Table<int?> {
  ExpenseTable({super.tableRelation}) : super(tableName: 'expenses') {
    updateTable = ExpenseUpdateTable(this);
    groupId = _i1.ColumnInt(
      'groupId',
      this,
    );
    paidByUserId = _i1.ColumnInt(
      'paidByUserId',
      this,
    );
    title = _i1.ColumnString(
      'title',
      this,
    );
    amount = _i1.ColumnDouble(
      'amount',
      this,
    );
    category = _i1.ColumnString(
      'category',
      this,
    );
    splitType = _i1.ColumnString(
      'splitType',
      this,
    );
    splitJson = _i1.ColumnString(
      'splitJson',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    notificationsSent = _i1.ColumnBool(
      'notificationsSent',
      this,
    );
    receiptUrl = _i1.ColumnString(
      'receiptUrl',
      this,
    );
    notes = _i1.ColumnString(
      'notes',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final ExpenseUpdateTable updateTable;

  late final _i1.ColumnInt groupId;

  late final _i1.ColumnInt paidByUserId;

  late final _i1.ColumnString title;

  late final _i1.ColumnDouble amount;

  late final _i1.ColumnString category;

  late final _i1.ColumnString splitType;

  late final _i1.ColumnString splitJson;

  late final _i1.ColumnString status;

  late final _i1.ColumnBool notificationsSent;

  late final _i1.ColumnString receiptUrl;

  late final _i1.ColumnString notes;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    groupId,
    paidByUserId,
    title,
    amount,
    category,
    splitType,
    splitJson,
    status,
    notificationsSent,
    receiptUrl,
    notes,
    createdAt,
  ];
}

class ExpenseInclude extends _i1.IncludeObject {
  ExpenseInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Expense.t;
}

class ExpenseIncludeList extends _i1.IncludeList {
  ExpenseIncludeList._({
    _i1.WhereExpressionBuilder<ExpenseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Expense.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Expense.t;
}

class ExpenseRepository {
  const ExpenseRepository._();

  /// Returns a list of [Expense]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Expense>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ExpenseTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ExpenseTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Expense] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Expense?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ExpenseTable>? where,
    int? offset,
    _i1.OrderByBuilder<ExpenseTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ExpenseTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Expense>(
      where: where?.call(Expense.t),
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Expense] by its [id] or null if no such row exists.
  Future<Expense?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Expense>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Expense]s in the list and returns the inserted rows.
  ///
  /// The returned [Expense]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Expense>> insert(
    _i1.DatabaseSession session,
    List<Expense> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Expense>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Expense] and returns the inserted row.
  ///
  /// The returned [Expense] will have its `id` field set.
  Future<Expense> insertRow(
    _i1.DatabaseSession session,
    Expense row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Expense>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Expense]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Expense>> update(
    _i1.DatabaseSession session,
    List<Expense> rows, {
    _i1.ColumnSelections<ExpenseTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Expense>(
      rows,
      columns: columns?.call(Expense.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Expense]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Expense> updateRow(
    _i1.DatabaseSession session,
    Expense row, {
    _i1.ColumnSelections<ExpenseTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Expense>(
      row,
      columns: columns?.call(Expense.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Expense] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Expense?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<ExpenseUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Expense>(
      id,
      columnValues: columnValues(Expense.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Expense]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Expense>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<ExpenseUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ExpenseTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ExpenseTable>? orderBy,
    _i1.OrderByListBuilder<ExpenseTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Expense>(
      columnValues: columnValues(Expense.t.updateTable),
      where: where(Expense.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Expense.t),
      orderByList: orderByList?.call(Expense.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Expense]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Expense>> delete(
    _i1.DatabaseSession session,
    List<Expense> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Expense>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Expense].
  Future<Expense> deleteRow(
    _i1.DatabaseSession session,
    Expense row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Expense>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Expense>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<ExpenseTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Expense>(
      where: where(Expense.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ExpenseTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Expense>(
      where: where?.call(Expense.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Expense] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<ExpenseTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Expense>(
      where: where(Expense.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
