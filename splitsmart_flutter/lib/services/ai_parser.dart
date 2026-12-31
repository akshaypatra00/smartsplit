import '../models/models.dart';

class ParsedExpenseDraft {
  final String title;
  final double amount;
  final ExpenseCategory category;
  final int? paidByUserId;
  final Set<int> participantIds;

  const ParsedExpenseDraft({
    required this.title,
    required this.amount,
    required this.category,
    this.paidByUserId,
    required this.participantIds,
  });
}

/// On-device demo fallback for AI parsing so the app works immediately.
/// When `AppConfig.useRemoteBackend == true`, swap calls to Serverpod's
/// `AiEndpoint` (where the LLM API key lives securely on the server).
class LocalAiParser {
  /// Parses phrases like: "Dinner 1200, split with Sita and Arjun"
  static ParsedExpenseDraft parseNaturalLanguage(
    String input,
    List<AppUser> members,
  ) {
    final cleaned = input.trim();
    final amountMatch = RegExp(r'(\d+(?:\.\d{1,2})?)').firstMatch(cleaned);
    final amount =
        amountMatch != null ? double.tryParse(amountMatch.group(1)!) ?? 0 : 0;

    final lower = cleaned.toLowerCase();
    final matchedMembers = members
        .where((m) => lower.contains(m.name.toLowerCase()))
        .map((m) => m.id)
        .toSet();

    // Always include "You" if mentioned or if "split with" names specific friends.
    final you = members.where((m) => m.name.toLowerCase() == 'you').firstOrNull;
    if (matchedMembers.isNotEmpty && you != null) {
      matchedMembers.add(you.id);
    }

    final participantIds = matchedMembers.isNotEmpty
        ? matchedMembers
        : members.map((m) => m.id).toSet();

    // Extract title by taking text before the first number or comma.
    var titlePart = cleaned;
    if (amountMatch != null && amountMatch.start > 0) {
      titlePart = cleaned.substring(0, amountMatch.start).trim();
    } else if (cleaned.contains(',')) {
      titlePart = cleaned.split(',').first.trim();
    }
    titlePart = titlePart.replaceAll(RegExp(r'[,:-]+$'), '').trim();
    if (titlePart.isEmpty) titlePart = 'Shared Expense';

    return ParsedExpenseDraft(
      title: _capitalize(titlePart),
      amount: amount.toDouble(),
      category: inferCategory(cleaned),
      paidByUserId: you?.id ?? members.first.id,
      participantIds: participantIds,
    );
  }

  /// Auto-categorisation based on keywords.
  static ExpenseCategory inferCategory(String text) {
    final l = text.toLowerCase();
    if (_any(l, ['dinner', 'lunch', 'breakfast', 'coffee', 'pizza', 'food', 'cafe', 'biryani', 'tea'])) {
      return ExpenseCategory.food;
    }
    if (_any(l, ['hotel', 'hostel', 'airbnb', 'stay', 'room', 'resort'])) {
      return ExpenseCategory.stay;
    }
    if (_any(l, ['fuel', 'petrol', 'uber', 'ola', 'cab', 'taxi', 'bus', 'train', 'flight', 'auto', 'scooter'])) {
      return ExpenseCategory.travel;
    }
    if (_any(l, ['milk', 'grocery', 'groceries', 'veggies', 'mart', 'supermarket'])) {
      return ExpenseCategory.groceries;
    }
    if (_any(l, ['wifi', 'internet', 'electric', 'water', 'bill', 'rent', 'gas'])) {
      return ExpenseCategory.utilities;
    }
    if (_any(l, ['movie', 'ticket', 'concert', 'party', 'game'])) {
      return ExpenseCategory.entertainment;
    }
    if (_any(l, ['shop', 'amazon', 'clothes', 'shoes'])) {
      return ExpenseCategory.shopping;
    }
    return ExpenseCategory.other;
  }

  /// Generates a sample structured receipt draft (mirrors server JSON schema)
  /// so judges/users can demo item-level splitting without a live API key.
  static ReceiptDraft sampleReceiptDraft(List<AppUser> members) {
    final allIds = members.map((m) => m.id).toSet();
    final firstTwo = members.take(2).map((m) => m.id).toSet();
    return ReceiptDraft(
      merchant: 'Baga Beach Shack',
      category: ExpenseCategory.food,
      items: [
        ReceiptItemDraft(
          id: 'i1',
          name: 'Grilled Prawns Platter',
          price: 680,
          assignedUserIds: allIds.isNotEmpty ? {...allIds} : {},
        ),
        ReceiptItemDraft(
          id: 'i2',
          name: 'Veg Hakka Noodles',
          price: 320,
          assignedUserIds: {...firstTwo},
        ),
        ReceiptItemDraft(
          id: 'i3',
          name: 'Fresh Lime Soda (x4)',
          price: 240,
          assignedUserIds: {...allIds},
        ),
      ],
      tax: 62,
      tip: 100,
    );
  }

  /// Generates a polite, copyable payment reminder message.
  static String politeReminder({
    required String groupName,
    required SimplifiedDebtModel debt,
  }) {
    return 'Hey ${debt.fromUser.name}! Quick friendly reminder from our "$groupName" SplitSmart ledger — '
        'your share to ${debt.toUser.name} is ₹${debt.amount.toStringAsFixed(0)}. '
        'No rush, just ping whenever you settle up via UPI or cash. Thanks! 😊';
  }

  static bool _any(String haystack, List<String> needles) =>
      needles.any(haystack.contains);

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
