import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';
import '../business/smtp_mailer.dart';
import '../generated/protocol.dart';

/// Real email/password + SMTP OTP verification endpoint backed by PostgreSQL.
///
/// Passwords are stored with a per-user random salt + SHA-256 digest.
/// Returns a typed [AuthResponse] (never returns passwordHash/salt).
class AuthEndpoint extends Endpoint {
  /// Generates a 6-digit OTP, stores it in `email_otps` (5-min expiry),
  /// and sends it via Gmail SMTP (configured in `config/passwords.yaml`).
  ///
  /// Returns `true` if sent via SMTP, or `false` if SMTP isn't configured yet
  /// (in which case the OTP is logged on the Serverpod console for dev testing).
  Future<bool> sendOtp(
    Session session, {
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@')) {
      throw ArgumentError('Please provide a valid email address.');
    }

    final existingUser = await AppUserRecord.db.findFirstRow(
      session,
      where: (u) => u.email.equals(normalizedEmail),
    );
    if (existingUser != null) {
      throw Exception('An account with $normalizedEmail already exists.');
    }

    final rng = Random.secure();
    final otpCode = (100000 + rng.nextInt(900000)).toString();
    final now = DateTime.now().toUtc();
    final expiresAt = now.add(const Duration(minutes: 5));

    // Upsert OTP row for this email
    final existingOtp = await EmailOtp.db.findFirstRow(
      session,
      where: (o) => o.email.equals(normalizedEmail),
    );
    if (existingOtp != null) {
      await EmailOtp.db.updateRow(
        session,
        existingOtp.copyWith(
          code: otpCode,
          expiresAt: expiresAt,
          createdAt: now,
        ),
      );
    } else {
      await EmailOtp.db.insertRow(
        session,
        EmailOtp(
          email: normalizedEmail,
          code: otpCode,
          expiresAt: expiresAt,
          createdAt: now,
        ),
      );
    }

    return SmtpMailer.sendOtpEmail(
      session,
      toEmail: normalizedEmail,
      otpCode: otpCode,
    );
  }

  /// Verifies the 6-digit OTP code from PostgreSQL and creates the user account.
  Future<AuthResponse> verifyOtpAndSignUp(
    Session session, {
    required String name,
    required String email,
    required String password,
    required String otpCode,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final otpRow = await EmailOtp.db.findFirstRow(
      session,
      where: (o) => o.email.equals(normalizedEmail),
    );

    if (otpRow == null) {
      throw Exception('No OTP requested for $normalizedEmail. Tap Resend OTP.');
    }
    if (DateTime.now().toUtc().isAfter(otpRow.expiresAt)) {
      throw Exception('OTP expired. Please tap Resend OTP.');
    }
    if (otpRow.code != otpCode.trim()) {
      throw Exception('Invalid OTP code. Please check your email.');
    }

    final response = await signUp(
      session,
      name: name,
      email: normalizedEmail,
      password: password,
    );

    // Clean up used OTP row
    await EmailOtp.db.deleteRow(session, otpRow);
    return response;
  }

  Future<AuthResponse> signUp(
    Session session, {
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || !normalizedEmail.contains('@')) {
      throw ArgumentError('Please provide a valid name and email.');
    }
    if (password.length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }

    final existing = await AppUserRecord.db.findFirstRow(
      session,
      where: (u) => u.email.equals(normalizedEmail),
    );
    if (existing != null) {
      throw Exception('An account with $normalizedEmail already exists.');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);

    final user = await AppUserRecord.db.insertRow(
      session,
      AppUserRecord(
        name: trimmedName,
        email: normalizedEmail,
        passwordHash: hash,
        passwordSalt: salt,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    return AuthResponse(
      userId: user.id!,
      name: user.name,
      email: user.email,
    );
  }

  Future<AuthResponse> signIn(
    Session session, {
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = await AppUserRecord.db.findFirstRow(
      session,
      where: (u) => u.email.equals(normalizedEmail),
    );
    if (user == null) {
      throw Exception('Invalid email or password.');
    }

    final expected = _hashPassword(password, user.passwordSalt);
    if (expected != user.passwordHash) {
      throw Exception('Invalid email or password.');
    }

    return AuthResponse(
      userId: user.id!,
      name: user.name,
      email: user.email,
    );
  }

  String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}
