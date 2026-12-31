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

abstract class EmailOtp
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  EmailOtp._({
    this.id,
    required this.email,
    required this.code,
    required this.expiresAt,
    required this.createdAt,
  });

  factory EmailOtp({
    int? id,
    required String email,
    required String code,
    required DateTime expiresAt,
    required DateTime createdAt,
  }) = _EmailOtpImpl;

  factory EmailOtp.fromJson(Map<String, dynamic> jsonSerialization) {
    return EmailOtp(
      id: jsonSerialization['id'] as int?,
      email: jsonSerialization['email'] as String,
      code: jsonSerialization['code'] as String,
      expiresAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = EmailOtpTable();

  static const db = EmailOtpRepository._();

  @override
  int? id;

  String email;

  String code;

  DateTime expiresAt;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [EmailOtp]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  EmailOtp copyWith({
    int? id,
    String? email,
    String? code,
    DateTime? expiresAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EmailOtp',
      if (id != null) 'id': id,
      'email': email,
      'code': code,
      'expiresAt': expiresAt.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EmailOtp',
      if (id != null) 'id': id,
      'email': email,
      'code': code,
      'expiresAt': expiresAt.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static EmailOtpInclude include() {
    return EmailOtpInclude._();
  }

  static EmailOtpIncludeList includeList({
    _i1.WhereExpressionBuilder<EmailOtpTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<EmailOtpTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<EmailOtpTable>? orderByList,
    EmailOtpInclude? include,
  }) {
    return EmailOtpIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EmailOtp.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(EmailOtp.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EmailOtpImpl extends EmailOtp {
  _EmailOtpImpl({
    int? id,
    required String email,
    required String code,
    required DateTime expiresAt,
    required DateTime createdAt,
  }) : super._(
         id: id,
         email: email,
         code: code,
         expiresAt: expiresAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [EmailOtp]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  EmailOtp copyWith({
    Object? id = _Undefined,
    String? email,
    String? code,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) {
    return EmailOtp(
      id: id is int? ? id : this.id,
      email: email ?? this.email,
      code: code ?? this.code,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class EmailOtpUpdateTable extends _i1.UpdateTable<EmailOtpTable> {
  EmailOtpUpdateTable(super.table);

  _i1.ColumnValue<String, String> email(String value) => _i1.ColumnValue(
    table.email,
    value,
  );

  _i1.ColumnValue<String, String> code(String value) => _i1.ColumnValue(
    table.code,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _i1.ColumnValue(
        table.expiresAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class EmailOtpTable extends _i1.Table<int?> {
  EmailOtpTable({super.tableRelation}) : super(tableName: 'email_otps') {
    updateTable = EmailOtpUpdateTable(this);
    email = _i1.ColumnString(
      'email',
      this,
    );
    code = _i1.ColumnString(
      'code',
      this,
    );
    expiresAt = _i1.ColumnDateTime(
      'expiresAt',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final EmailOtpUpdateTable updateTable;

  late final _i1.ColumnString email;

  late final _i1.ColumnString code;

  late final _i1.ColumnDateTime expiresAt;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    email,
    code,
    expiresAt,
    createdAt,
  ];
}

class EmailOtpInclude extends _i1.IncludeObject {
  EmailOtpInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => EmailOtp.t;
}

class EmailOtpIncludeList extends _i1.IncludeList {
  EmailOtpIncludeList._({
    _i1.WhereExpressionBuilder<EmailOtpTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(EmailOtp.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => EmailOtp.t;
}

class EmailOtpRepository {
  const EmailOtpRepository._();

  /// Returns a list of [EmailOtp]s matching the given query parameters.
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
  Future<List<EmailOtp>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<EmailOtpTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<EmailOtpTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<EmailOtpTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<EmailOtp>(
      where: where?.call(EmailOtp.t),
      orderBy: orderBy?.call(EmailOtp.t),
      orderByList: orderByList?.call(EmailOtp.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [EmailOtp] matching the given query parameters.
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
  Future<EmailOtp?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<EmailOtpTable>? where,
    int? offset,
    _i1.OrderByBuilder<EmailOtpTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<EmailOtpTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<EmailOtp>(
      where: where?.call(EmailOtp.t),
      orderBy: orderBy?.call(EmailOtp.t),
      orderByList: orderByList?.call(EmailOtp.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [EmailOtp] by its [id] or null if no such row exists.
  Future<EmailOtp?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<EmailOtp>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [EmailOtp]s in the list and returns the inserted rows.
  ///
  /// The returned [EmailOtp]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<EmailOtp>> insert(
    _i1.DatabaseSession session,
    List<EmailOtp> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<EmailOtp>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [EmailOtp] and returns the inserted row.
  ///
  /// The returned [EmailOtp] will have its `id` field set.
  Future<EmailOtp> insertRow(
    _i1.DatabaseSession session,
    EmailOtp row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<EmailOtp>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [EmailOtp]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<EmailOtp>> update(
    _i1.DatabaseSession session,
    List<EmailOtp> rows, {
    _i1.ColumnSelections<EmailOtpTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<EmailOtp>(
      rows,
      columns: columns?.call(EmailOtp.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EmailOtp]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<EmailOtp> updateRow(
    _i1.DatabaseSession session,
    EmailOtp row, {
    _i1.ColumnSelections<EmailOtpTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<EmailOtp>(
      row,
      columns: columns?.call(EmailOtp.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EmailOtp] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<EmailOtp?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<EmailOtpUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<EmailOtp>(
      id,
      columnValues: columnValues(EmailOtp.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [EmailOtp]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<EmailOtp>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<EmailOtpUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<EmailOtpTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<EmailOtpTable>? orderBy,
    _i1.OrderByListBuilder<EmailOtpTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<EmailOtp>(
      columnValues: columnValues(EmailOtp.t.updateTable),
      where: where(EmailOtp.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EmailOtp.t),
      orderByList: orderByList?.call(EmailOtp.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [EmailOtp]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<EmailOtp>> delete(
    _i1.DatabaseSession session,
    List<EmailOtp> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<EmailOtp>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [EmailOtp].
  Future<EmailOtp> deleteRow(
    _i1.DatabaseSession session,
    EmailOtp row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<EmailOtp>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<EmailOtp>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<EmailOtpTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<EmailOtp>(
      where: where(EmailOtp.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<EmailOtpTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<EmailOtp>(
      where: where?.call(EmailOtp.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [EmailOtp] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<EmailOtpTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<EmailOtp>(
      where: where(EmailOtp.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
