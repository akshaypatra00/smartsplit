import 'dart:convert';
import 'dart:math';

/// Generates short human-friendly invite codes such as `GOA-4F8K`.
String generateInviteCode(String groupName) {
  final prefix = groupName
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]'), '')
      .padRight(3, 'X')
      .substring(0, 3);
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rng = Random.secure();
  final suffix = List.generate(4, (_) => chars[rng.nextInt(chars.length)]).join();
  return '$prefix-$suffix';
}

/// Server-side JSON prompt helper for receipt scanning & natural language entry.
class AiPromptTemplates {
  static const receiptSystemPrompt = '''
You are SplitSmart's receipt parser. Extract structured JSON from the receipt image.
Return ONLY valid JSON matching this schema:
{
  "merchant": "string",
  "category": "food | travel | stay | groceries | utilities | entertainment | shopping | other",
  "currency": "INR",
  "items": [
    { "name": "string", "quantity": 1, "price": 0.0 }
  ],
  "tax": 0.0,
  "tip": 0.0,
  "total": 0.0
}
Never invent items. If unreadable, return an empty items array and set total to 0.
''';

  static String naturalLanguagePrompt(
    String input,
    List<String> memberNames,
  ) {
    return jsonEncode({
      'instruction':
          'Parse the expense description into JSON with fields: title, amount, '
          'category (food|travel|stay|groceries|utilities|entertainment|shopping|other), '
          'paidBy (name or null), splitAmong (array of matching member names).',
      'members': memberNames,
      'text': input,
    });
  }
}
