import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import '../business/helpers.dart';

/// Server-side AI proxy endpoint powered by Google Gemini.
///
/// Security guarantee (Section 5.4 & Section 10):
/// The Gemini API key lives ONLY in `splitsmart_server/config/passwords.yaml`
/// (and Serverpod Cloud secrets) and is NEVER bundled inside the Flutter app.
class AiEndpoint extends Endpoint {
  static const _fallbackModels = [
    'gemini-2.5-flash',
    'gemini-3.8-flash',
  ];

  Future<String> _callGeminiWithFallback(
    Session session,
    Map<String, dynamic> payload,
  ) async {
    final apiKey = session.serverpod.getPassword('geminiApiKey');
    if (apiKey == null || apiKey.isEmpty || apiKey.startsWith('YOUR_')) {
      throw StateError(
        'geminiApiKey is not configured in splitsmart_server/config/passwords.yaml.',
      );
    }

    String? lastError;
    for (final model in _fallbackModels) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
      );
      try {
        final response = await http
            .post(
              uri,
              headers: {'content-type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 25));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>;
          final parts = candidates.first['content']['parts'] as List<dynamic>;
          return parts.first['text'] as String;
        }

        lastError = '$model (${response.statusCode}): ${response.body}';
        session.log('Gemini fallback after error on $lastError',
            level: LogLevel.warning);
      } catch (e) {
        lastError = '$model: $e';
        session.log('Gemini timeout/error on $lastError',
            level: LogLevel.warning);
      }
    }

    throw Exception('All Gemini models failed. Last error: $lastError');
  }

  /// Sends a base64-encoded receipt image to Gemini Vision and returns
  /// structured JSON (merchant, category, items, tax, tip, total).
  Future<String> parseReceiptImage(
    Session session, {
    required String imageBase64,
    required String mimeType,
  }) {
    return _callGeminiWithFallback(session, {
      'systemInstruction': {
        'parts': [
          {'text': AiPromptTemplates.receiptSystemPrompt},
        ],
      },
      'contents': [
        {
          'parts': [
            {
              'text':
                  'Extract merchant, category, line items, tax, tip, and total as valid JSON only.',
            },
            {
              'inlineData': {
                'mimeType': mimeType,
                'data': imageBase64,
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.1,
      },
    });
  }

  /// Parses natural-language input such as
  /// "Dinner 1200, split with Sita and Arjun" into structured JSON.
  Future<String> parseNaturalLanguageExpense(
    Session session, {
    required String text,
    required List<String> memberNames,
  }) {
    return _callGeminiWithFallback(session, {
      'contents': [
        {
          'parts': [
            {
              'text': AiPromptTemplates.naturalLanguagePrompt(text, memberNames),
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.1,
      },
    });
  }

  /// Transcribes recorded voice audio using Deepgram Nova-2, then uses Gemini
  /// to turn the spoken command into an executable SplitSmart action JSON.
  Future<String> processVoiceCommand(
    Session session, {
    required String audioBase64,
    required String mimeType,
    required String groupsContextJson,
  }) async {
    final deepgramKey = session.serverpod.getPassword('deepgramApiKey')?.trim();
    if (deepgramKey == null ||
        deepgramKey.isEmpty ||
        deepgramKey.startsWith('YOUR_')) {
      throw StateError(
        'deepgramApiKey is not configured in splitsmart_server/config/passwords.yaml.',
      );
    }

    final audioBytes = base64Decode(audioBase64);
    final dgResponse = await http
        .post(
          Uri.parse(
            'https://api.deepgram.com/v1/listen?model=nova-2&smart_format=true&language=en',
          ),
          headers: {
            'Authorization': 'Token $deepgramKey',
            'Content-Type': mimeType,
          },
          body: audioBytes,
        )
        .timeout(const Duration(seconds: 25));

    if (dgResponse.statusCode < 200 || dgResponse.statusCode >= 300) {
      throw Exception(
        'Deepgram transcription failed (${dgResponse.statusCode}): ${dgResponse.body}',
      );
    }

    final dgJson = jsonDecode(dgResponse.body) as Map<String, dynamic>;
    final channels =
        dgJson['results']?['channels'] as List<dynamic>? ?? const [];
    final alternatives = channels.isNotEmpty
        ? (channels.first['alternatives'] as List<dynamic>? ?? const [])
        : const [];
    final transcript = alternatives.isNotEmpty
        ? ((alternatives.first['transcript'] as String?) ?? '').trim()
        : '';

    if (transcript.isEmpty) {
      return jsonEncode({
        'transcript': '',
        'action': 'unknown',
        'reply': 'I could not hear anything clearly. Please try speaking again.',
      });
    }

    final prompt = '''
You are SplitSmart's Voice AI Agent. Convert the user's spoken command into a single JSON action.
Available groups & members context:
$groupsContextJson

User said: "$transcript"

Return ONLY valid JSON matching this schema:
{
  "transcript": "$transcript",
  "action": "add_expense | create_group | join_group | settle_up | send_reminder | open_scan | unknown",
  "groupName": "matching group name or new group name or null",
  "title": "expense title or null",
  "amount": 0.0,
  "category": "food | travel | stay | groceries | utilities | entertainment | shopping | other",
  "paidBy": "member name or null",
  "splitAmong": ["member names"],
  "inviteCode": "code or null",
  "targetPerson": "member name for settle_up/send_reminder or null",
  "reply": "Short friendly confirmation message explaining what you understood"
}
''';

    final actionJson = await _callGeminiWithFallback(session, {
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.1,
      },
    });

    // Ensure transcript is always preserved in the returned JSON
    final parsed = jsonDecode(actionJson) as Map<String, dynamic>;
    parsed['transcript'] = transcript;
    return jsonEncode(parsed);
  }
}
