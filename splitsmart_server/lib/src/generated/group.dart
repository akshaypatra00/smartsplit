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

abstract class Group implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Group._({
    this.id,
    required this.name,
    required this.inviteCode,
    required this.createdBy,
    required this.createdAt,
  });

  factory Group({
    int? id,
    required String name,
    required String inviteCode,
    required int createdBy,
    required DateTime createdAt,
  }) = _GroupImpl;

  factory Group.fromJson(Map<String, dynamic> jsonSerialization) {
    return Group(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      inviteCode: jsonSerialization['inviteCode'] as String,
      createdBy: jsonSerialization['createdBy'] as int,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = GroupTable();

  static const db = GroupRepository._();

  @override
  int? id;

  String name;

  String inviteCode;

  int createdBy;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Group]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Group copyWith({
    int? id,
    String? name,
    String? inviteCode,
    int? createdBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Group',
      if (id != null) 'id': id,
      'name': name,
      'inviteCode': inviteCode,
      'createdBy': createdBy,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Group',
      if (id != null) 'id': id,
      'name': name,
      'inviteCode': inviteCode,
      'createdBy': createdBy,
      'createdAt': createdAt.toJson(),
    };
  }

  static GroupInclude include() {
    return GroupInclude._();
  }

  static GroupIncludeList includeList({
    _i1.WhereExpressionBuilder<GroupTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GroupTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GroupTable>? orderByList,
    GroupInclude? include,
  }) {
    return GroupIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Group.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Group.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GroupImpl extends Group {
  _GroupImpl({
    int? id,
    required String name,
    required String inviteCode,
    required int createdBy,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         inviteCode: inviteCode,
         createdBy: createdBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Group]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Group copyWith({
    Object? id = _Undefined,
    String? name,
    String? inviteCode,
    int? createdBy,
    DateTime? createdAt,
  }) {
    return Group(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class GroupUpdateTable extends _i1.UpdateTable<GroupTable> {
  GroupUpdateTable(super.table);

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> inviteCode(String value) => _i1.ColumnValue(
    table.inviteCode,
    value,
  );

  _i1.ColumnValue<int, int> createdBy(int value) => _i1.ColumnValue(
    table.createdBy,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class GroupTable extends _i1.Table<int?> {
  GroupTable({super.tableRelation}) : super(tableName: 'groups') {
    updateTable = GroupUpdateTable(this);
    name = _i1.ColumnString(
      'name',
      this,
    );
    inviteCode = _i1.ColumnString(
      'inviteCode',
      this,
    );
    createdBy = _i1.ColumnInt(
      'createdBy',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final GroupUpdateTable updateTable;

  late final _i1.ColumnString name;

  late final _i1.ColumnString inviteCode;

  late final _i1.ColumnInt createdBy;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    name,
    inviteCode,
    createdBy,
    createdAt,
  ];
}

class GroupInclude extends _i1.IncludeObject {
  GroupInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Group.t;
}

class GroupIncludeList extends _i1.IncludeList {
  GroupIncludeList._({
    _i1.WhereExpressionBuilder<GroupTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Group.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Group.t;
}

class GroupRepository {
  const GroupRepository._();

  /// Returns a list of [Group]s matching the given query parameters.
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
  Future<List<Group>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GroupTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GroupTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GroupTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Group>(
      where: where?.call(Group.t),
      orderBy: orderBy?.call(Group.t),
      orderByList: orderByList?.call(Group.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Group] matching the given query parameters.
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
  Future<Group?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GroupTable>? where,
    int? offset,
    _i1.OrderByBuilder<GroupTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GroupTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Group>(
      where: where?.call(Group.t),
      orderBy: orderBy?.call(Group.t),
      orderByList: orderByList?.call(Group.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Group] by its [id] or null if no such row exists.
  Future<Group?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Group>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Group]s in the list and returns the inserted rows.
  ///
  /// The returned [Group]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Group>> insert(
    _i1.DatabaseSession session,
    List<Group> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Group>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Group] and returns the inserted row.
  ///
  /// The returned [Group] will have its `id` field set.
  Future<Group> insertRow(
    _i1.DatabaseSession session,
    Group row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Group>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Group]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Group>> update(
    _i1.DatabaseSession session,
    List<Group> rows, {
    _i1.ColumnSelections<GroupTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Group>(
      rows,
      columns: columns?.call(Group.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Group]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Group> updateRow(
    _i1.DatabaseSession session,
    Group row, {
    _i1.ColumnSelections<GroupTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Group>(
      row,
      columns: columns?.call(Group.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Group] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Group?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<GroupUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Group>(
      id,
      columnValues: columnValues(Group.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Group]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Group>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<GroupUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<GroupTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GroupTable>? orderBy,
    _i1.OrderByListBuilder<GroupTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Group>(
      columnValues: columnValues(Group.t.updateTable),
      where: where(Group.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Group.t),
      orderByList: orderByList?.call(Group.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Group]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Group>> delete(
    _i1.DatabaseSession session,
    List<Group> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Group>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Group].
  Future<Group> deleteRow(
    _i1.DatabaseSession session,
    Group row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Group>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Group>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GroupTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Group>(
      where: where(Group.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GroupTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Group>(
      where: where?.call(Group.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Group] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GroupTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Group>(
      where: where(Group.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
