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

abstract class AppUserRecord implements _i1.SerializableModel {
  AppUserRecord._({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    this.lastSeenAt,
    required this.createdAt,
  });

  factory AppUserRecord({
    int? id,
    required String name,
    required String email,
    required String passwordHash,
    required String passwordSalt,
    DateTime? lastSeenAt,
    required DateTime createdAt,
  }) = _AppUserRecordImpl;

  factory AppUserRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppUserRecord(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      email: jsonSerialization['email'] as String,
      passwordHash: jsonSerialization['passwordHash'] as String,
      passwordSalt: jsonSerialization['passwordSalt'] as String,
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['lastSeenAt']),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String email;

  String passwordHash;

  String passwordSalt;

  DateTime? lastSeenAt;

  DateTime createdAt;

  /// Returns a shallow copy of this [AppUserRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AppUserRecord copyWith({
    int? id,
    String? name,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    DateTime? lastSeenAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppUserRecord',
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      if (lastSeenAt != null) 'lastSeenAt': lastSeenAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AppUserRecordImpl extends AppUserRecord {
  _AppUserRecordImpl({
    int? id,
    required String name,
    required String email,
    required String passwordHash,
    required String passwordSalt,
    DateTime? lastSeenAt,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         email: email,
         passwordHash: passwordHash,
         passwordSalt: passwordSalt,
         lastSeenAt: lastSeenAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AppUserRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AppUserRecord copyWith({
    Object? id = _Undefined,
    String? name,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    Object? lastSeenAt = _Undefined,
    DateTime? createdAt,
  }) {
    return AppUserRecord(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      lastSeenAt: lastSeenAt is DateTime? ? lastSeenAt : this.lastSeenAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
