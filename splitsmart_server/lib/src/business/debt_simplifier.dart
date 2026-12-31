/// Greedy debt-simplification algorithm (Section 5.3 of SplitSmart spec).
///
/// 1. Calculate each member's net balance (total paid - total share + settlements).
/// 2. Separate members into creditors (> 0) and debtors (< 0).
/// 3. Repeatedly match the largest debtor with the largest creditor and settle
///    as much as possible.
/// 4. Continue until all balances are within rounding tolerance.
class DebtSimplifier {
  static List<TransferInstruction> simplify(Map<int, double> netBalances) {
    const epsilon = 0.01;
    final creditors = <MapEntry<int, double>>[];
    final debtors = <MapEntry<int, double>>[];

    netBalances.forEach((userId, balance) {
      final rounded = _round2(balance);
      if (rounded > epsilon) {
        creditors.add(MapEntry(userId, rounded));
      } else if (rounded < -epsilon) {
        debtors.add(MapEntry(userId, -rounded));
      }
    });

    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    final transfers = <TransferInstruction>[];
    var i = 0;
    var j = 0;

    while (i < debtors.length && j < creditors.length) {
      final debtor = debtors[i];
      final creditor = creditors[j];
      final settled = debtor.value < creditor.value
          ? debtor.value
          : creditor.value;

      if (settled > epsilon) {
        transfers.add(
          TransferInstruction(
            fromUserId: debtor.key,
            toUserId: creditor.key,
            amount: _round2(settled),
          ),
        );
      }

      final remainingDebt = _round2(debtor.value - settled);
      final remainingCredit = _round2(creditor.value - settled);

      debtors[i] = MapEntry(debtor.key, remainingDebt);
      creditors[j] = MapEntry(creditor.key, remainingCredit);

      if (remainingDebt <= epsilon) i++;
      if (remainingCredit <= epsilon) j++;
    }

    return transfers;
  }

  static double _round2(double value) => (value * 100).roundToDouble() / 100;
}

class TransferInstruction {
  final int fromUserId;
  final int toUserId;
  final double amount;

  const TransferInstruction({
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
  });
}
