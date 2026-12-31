import 'package:flutter_test/flutter_test.dart';
import 'package:splitsmart_flutter/models/models.dart';
import 'package:splitsmart_flutter/services/ai_parser.dart';
import 'package:splitsmart_flutter/services/split_engine.dart';

void main() {
  const ravi = AppUser(id: 1, name: 'Ravi', email: 'ravi@example.com');
  const sita = AppUser(id: 2, name: 'Sita', email: 'sita@example.com');
  const arjun = AppUser(id: 3, name: 'Arjun', email: 'arjun@example.com');
  const you = AppUser(id: 4, name: 'You', email: 'you@splitsmart.app');
  const members = [ravi, sita, arjun, you];

  test('Section 5.2 worked example simplifies to 3 transfers', () {
    final balances = SplitEngine.calculateBalances(
      members: members,
      expenses: [
        ExpenseModel(
          id: 1,
          groupId: 1,
          paidByUserId: 1,
          title: 'Hotel',
          amount: 4000,
          category: ExpenseCategory.stay,
          splitType: SplitType.equal,
          shares: SplitEngine.computeEqualShares(4000, [1, 2, 3, 4]),
          createdAt: DateTime.now(),
        ),
        ExpenseModel(
          id: 2,
          groupId: 1,
          paidByUserId: 2,
          title: 'Food',
          amount: 1200,
          category: ExpenseCategory.food,
          splitType: SplitType.equal,
          shares: SplitEngine.computeEqualShares(1200, [1, 2, 3, 4]),
          createdAt: DateTime.now(),
        ),
        ExpenseModel(
          id: 3,
          groupId: 1,
          paidByUserId: 3,
          title: 'Fuel',
          amount: 800,
          category: ExpenseCategory.travel,
          splitType: SplitType.equal,
          shares: SplitEngine.computeEqualShares(800, [1, 2, 3, 4]),
          createdAt: DateTime.now(),
        ),
      ],
      settlements: const [],
    );

    final simplified = SplitEngine.simplifyDebts(balances);
    expect(simplified.length, 3);
    expect(simplified.first.fromUser.name, 'You');
    expect(simplified.first.toUser.name, 'Ravi');
    expect(simplified.first.amount, 1500);
  });

  test('LocalAiParser parses natural language entry correctly', () {
    final draft = LocalAiParser.parseNaturalLanguage(
      'Dinner 1200, split with Sita and Arjun',
      members,
    );
    expect(draft.title, 'Dinner');
    expect(draft.amount, 1200);
    expect(draft.category, ExpenseCategory.food);
    expect(draft.participantIds, containsAll([2, 3, 4]));
  });
}
