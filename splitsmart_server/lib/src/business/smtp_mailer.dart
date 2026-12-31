import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// Shared Brevo Transactional Email Service used for both OTP verification
/// and bill-split notifications.
///
/// Required keys in `splitsmart_server/config/passwords.yaml` or
/// Serverpod Cloud (`scloud password set`):
///   brevoApiKey: 'xkeysib-...'
///   brevoSenderEmail: 'your-verified-sender@gmail.com'
/// Optional Brevo template IDs (if using hosted Brevo templates):
///   brevoOweTemplateId: '1'
///   brevoReceiveTemplateId: '2'
class SmtpMailer {
  static const _brevoEndpoint = 'https://api.brevo.com/v3/smtp/email';

  /// Core Brevo API sender. If [templateId] is provided, sends using Brevo's
  /// hosted template with [params]; otherwise sends [htmlContent].
  static Future<void> sendTransactionalEmail(
    Session session, {
    required String toEmail,
    required String toName,
    required String subject,
    required String htmlContent,
    int? templateId,
    Map<String, dynamic>? params,
  }) async {
    final apiKey = session.serverpod.getPassword('brevoApiKey')?.trim();
    final senderEmail =
        session.serverpod.getPassword('brevoSenderEmail')?.trim();

    if (apiKey == null ||
        apiKey.isEmpty ||
        apiKey.startsWith('YOUR_') ||
        senderEmail == null ||
        senderEmail.isEmpty ||
        senderEmail.startsWith('YOUR_')) {
      throw StateError(
        'Brevo is not configured on the server. '
        'Run: scloud password set brevoApiKey YOUR_BREVO_API_KEY '
        'and scloud password set brevoSenderEmail YOUR_VERIFIED_EMAIL',
      );
    }

    final payload = <String, dynamic>{
      'sender': {
        'name': 'SplitSmart',
        'email': senderEmail,
      },
      'to': [
        {
          'email': toEmail,
          if (toName.isNotEmpty) 'name': toName,
        },
      ],
      if (templateId != null) ...{
        'templateId': templateId,
        if (params != null) 'params': params,
      } else ...{
        'subject': subject,
        'htmlContent': htmlContent,
      },
    };

    final response = await http.post(
      Uri.parse(_brevoEndpoint),
      headers: {
        'accept': 'application/json',
        'content-type': 'application/json',
        'api-key': apiKey,
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Brevo email delivery failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  static Future<bool> sendOtpEmail(
    Session session, {
    required String toEmail,
    required String otpCode,
  }) async {
    await sendTransactionalEmail(
      session,
      toEmail: toEmail,
      toName: '',
      subject: 'Your SplitSmart Verification Code: $otpCode',
      htmlContent: '''
<div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; max-width: 440px; margin: 0 auto; background: #FAF6EE; border-radius: 18px; overflow: hidden; border: 1px solid #EAE2D2;">
  <div style="background: #E8D7A7; padding: 24px 28px;">
    <h1 style="margin: 0; color: #0F1B33; font-size: 26px;">SplitSmart</h1>
    <p style="margin: 4px 0 0; color: #141B29; font-size: 13px;">Split bills, not friendships.</p>
  </div>
  <div style="padding: 28px;">
    <p style="margin: 0 0 12px; color: #141B29; font-size: 15px;">Hi there,</p>
    <p style="margin: 0 0 20px; color: #6B655B; font-size: 14px; line-height: 1.5;">
      Use the 6-digit verification code below to finish creating your SplitSmart account. It expires in <strong>5 minutes</strong>.
    </p>
    <div style="background: #0F1B33; color: #E8D7A7; font-size: 32px; font-weight: 800; letter-spacing: 8px; text-align: center; padding: 18px; border-radius: 14px;">
      $otpCode
    </div>
    <p style="margin: 20px 0 0; color: #6B655B; font-size: 12px;">
      If you didn't request this code, you can safely ignore this email.
    </p>
  </div>
</div>
''',
    );

    session.log('[OTP] Sent verification email via Brevo to $toEmail');
    return true;
  }
}
