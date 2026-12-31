import 'package:splitsmart_server/src/business/debt_simplifier.dart';
import 'package:splitsmart_server/src/business/split_calculator.dart';
import 'package:test/test.dart';

void main() {
  group('SplitCalculator', () {
    test('equal split divides evenly with rounding remainder on last member', () {
      final shares = SplitCalculator.computeShares(
        totalAmount: 100,
        splitType: 'equal',
        memberIds: [1, 2, 3],
      );
      expect(shares[1], 33.33);
      expect(shares[2], 33.33);
      expect(shares[3], 33.34);
    });

    test('percentage split validates 100% total', () {
      final shares = SplitCalculator.computeShares(
        totalAmount: 1000,
        splitType: 'percentage',
        memberIds: [1, 2],
        rawValues: {1: 60, 2: 40},
      );
      expect(shares[1], 600);
      expect(shares[2], 400);
    });
  });

  group('DebtSimplifier', () {
    test('matches Section 5.2 worked example (4-person trip)', () {
      // Ravi (1) paid 4000, Sita (2) paid 1200, Arjun (3) paid 800, You (4) paid 0
      // Total = 6000, fair share = 1500 each.
      final transfers = DebtSimplifier.simplify({
        1: 2500.0, // Ravi is owed 2500
        2: -300.0, // Sita owes 300
        3: -700.0, // Arjun owes 700
        4: -1500.0, // You owe 1500
      });

      expect(transfers.length, 3);
      expect(transfers[0].fromUserId, 4);
      expect(transfers[0].toUserId, 1);
      expect(transfers[0].amount, 1500.0);
      expect(transfers[1].fromUserId, 3);
      expect(transfers[1].toUserId, 1);
      expect(transfers[1].amount, 700.0);
      expect(transfers[2].fromUserId, 2);
      expect(transfers[2].toUserId, 1);
      expect(transfers[2].amount, 300.0);
    });
  });
}
