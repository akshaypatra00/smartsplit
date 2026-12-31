import 'dart:math';
import '../models/models.dart';

class SplitEngine {
  /// Mirrors server-side `SplitCalculator.computeShares`.
  static Map<int, double> computeEqualShares(
    double totalAmount,
    List<int> memberIds,
  ) {
    if (memberIds.isEmpty) return {};
    final base = _round2(totalAmount / memberIds.length);
    final result = <int, double>{};
    var distributed = 0.0;
    for (var i = 0; i < memberIds.length; i++) {
      if (i == memberIds.length - 1) {
        result[memberIds[i]] = _round2(totalAmount - distributed);
      } else {
        result[memberIds[i]] = base;
        distributed += base;
      }
    }
    return result;
  }

  /// Computes per-user net balances (paid - share + settlements).
  static List<MemberBalanceModel> calculateBalances({
    required List<AppUser> members,
    required List<ExpenseModel> expenses,
    required List<SettlementModel> settlements,
  }) {
    final paid = <int, double>{for (final m in members) m.id: 0};
    final share = <int, double>{for (final m in members) m.id: 0};

    for (final e in expenses) {
      paid[e.paidByUserId] = (paid[e.paidByUserId] ?? 0) + e.amount;
      e.shares.forEach((uid, value) {
        share[uid] = (share[uid] ?? 0) + value;
      });
    }

    for (final s in settlements) {
      paid[s.fromUserId] = (paid[s.fromUserId] ?? 0) + s.amount;
      share[s.toUserId] = (share[s.toUserId] ?? 0) + s.amount;
    }

    return members.map((m) {
      final p = _round2(paid[m.id] ?? 0);
      final sh = _round2(share[m.id] ?? 0);
      return MemberBalanceModel(
        user: m,
        totalPaid: p,
        totalShare: sh,
        netBalance: _round2(p - sh),
      );
    }).toList();
  }

  /// Greedy debt-simplification algorithm matching Section 5.3.
  static List<SimplifiedDebtModel> simplifyDebts(
    List<MemberBalanceModel> balances,
  ) {
    const eps = 0.01;
    final creditors = <MapEntry<AppUser, double>>[];
    final debtors = <MapEntry<AppUser, double>>[];

    for (final b in balances) {
      if (b.netBalance > eps) {
        creditors.add(MapEntry(b.user, _round2(b.netBalance)));
      } else if (b.netBalance < -eps) {
        debtors.add(MapEntry(b.user, _round2(-b.netBalance)));
      }
    }

    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    final result = <SimplifiedDebtModel>[];
    var i = 0;
    var j = 0;

    while (i < debtors.length && j < creditors.length) {
      final d = debtors[i];
      final c = creditors[j];
      final amount = d.value < c.value ? d.value : c.value;

      if (amount > eps) {
        result.add(
          SimplifiedDebtModel(
            fromUser: d.key,
            toUser: c.key,
            amount: _round2(amount),
          ),
        );
      }

      final remD = _round2(d.value - amount);
      final remC = _round2(c.value - amount);
      debtors[i] = MapEntry(d.key, remD);
      creditors[j] = MapEntry(c.key, remC);

      if (remD <= eps) i++;
      if (remC <= eps) j++;
    }

    return result;
  }

  static String generateInviteCode(String groupName) {
    final prefix = groupName
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '')
        .padRight(3, 'X')
        .substring(0, 3);
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = Random();
    final suffix = List.generate(4, (_) => chars[rng.nextInt(chars.length)]).join();
    return '$prefix-$suffix';
  }

  static double _round2(double value) => (value * 100).roundToDouble() / 100;
}
