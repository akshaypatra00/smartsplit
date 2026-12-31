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

abstract class EmailOtp implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String email;

  String code;

  DateTime expiresAt;

  DateTime createdAt;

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
