import 'package:intl/intl.dart';
import 'app_config.dart';

class Formatters {
  static final NumberFormat _currency = NumberFormat('#,##0.##');
  static final DateFormat _shortDate = DateFormat('d MMM, h:mm a');

  static String money(double amount) {
    final abs = amount.abs();
    final formatted = _currency.format(abs);
    return '${AppConfig.currencySymbol}$formatted';
  }

  static String signedMoney(double amount) {
    if (amount > 0.01) return '+${money(amount)}';
    if (amount < -0.01) return '-${money(amount)}';
    return money(0);
  }

  static String date(DateTime dt) => _shortDate.format(dt.toLocal());
}
