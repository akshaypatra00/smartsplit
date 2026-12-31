import 'dart:convert';

/// Validates and computes exact per-user shares for equal, custom, or
/// percentage-based expense splits.
class SplitCalculator {
  /// Returns a JSON-serializable map of `userId -> shareAmount`.
  static Map<int, double> computeShares({
    required double totalAmount,
    required String splitType,
    required List<int> memberIds,
    Map<int, double>? rawValues,
  }) {
    if (totalAmount <= 0) {
      throw ArgumentError('Total amount must be greater than zero.');
    }
    if (memberIds.isEmpty) {
      throw ArgumentError('At least one member must share the expense.');
    }

    switch (splitType) {
      case 'equal':
        final base = _round2(totalAmount / memberIds.length);
        final shares = <int, double>{};
        var distributed = 0.0;
        for (var i = 0; i < memberIds.length; i++) {
          if (i == memberIds.length - 1) {
            shares[memberIds[i]] = _round2(totalAmount - distributed);
          } else {
            shares[memberIds[i]] = base;
            distributed += base;
          }
        }
        return shares;

      case 'custom':
      case 'itemized':
        if (rawValues == null || rawValues.isEmpty) {
          throw ArgumentError('Custom split values are required.');
        }
        final sum = rawValues.values.fold<double>(0, (a, b) => a + b);
        if ((sum - totalAmount).abs() > 0.05) {
          throw ArgumentError(
            'Custom shares (${sum.toStringAsFixed(2)}) must sum to total '
            '(${totalAmount.toStringAsFixed(2)}).',
          );
        }
        return rawValues.map((k, v) => MapEntry(k, _round2(v)));

      case 'percentage':
        if (rawValues == null || rawValues.isEmpty) {
          throw ArgumentError('Percentage split values are required.');
        }
        final pctSum = rawValues.values.fold<double>(0, (a, b) => a + b);
        if ((pctSum - 100.0).abs() > 0.1) {
          throw ArgumentError(
            'Percentages (${pctSum.toStringAsFixed(1)}%) must sum to 100%.',
          );
        }
        final shares = <int, double>{};
        final keys = rawValues.keys.toList();
        var distributed = 0.0;
        for (var i = 0; i < keys.length; i++) {
          final id = keys[i];
          if (i == keys.length - 1) {
            shares[id] = _round2(totalAmount - distributed);
          } else {
            final share = _round2(totalAmount * (rawValues[id]! / 100.0));
            shares[id] = share;
            distributed += share;
          }
        }
        return shares;

      default:
        throw ArgumentError('Unsupported split type: $splitType');
    }
  }

  /// Parses `splitJson` stored on the Expense table into `Map<int, double>`.
  static Map<int, double> decodeSplitJson(String splitJson) {
    final decoded = jsonDecode(splitJson) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(int.parse(key), (value as num).toDouble()),
    );
  }

  /// Encodes `Map<int, double>` to the `splitJson` column string.
  static String encodeSplitJson(Map<int, double> shares) {
    return jsonEncode(shares.map((k, v) => MapEntry(k.toString(), _round2(v))));
  }

  static double _round2(double value) => (value * 100).roundToDouble() / 100;
}
