import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount, {String symbol = '\$'}) {
    final bool isNegative = amount < 0;
    final double absAmount = amount.abs();
    final NumberFormat fmt = NumberFormat('#,##0.00');
    return '${isNegative ? '-' : ''}$symbol${fmt.format(absAmount)}';
  }

  static String formatCompact(double amount, {String symbol = '\$'}) {
    final bool isNegative = amount < 0;
    final double absAmount = amount.abs();
    final String formatted = NumberFormat.compact().format(absAmount);
    return '${isNegative ? '-' : ''}$symbol$formatted';
  }

  static String formatPercent(double value) {
    return '${value.toStringAsFixed(1)}%';
  }

  static String formatQuantity(num qty) {
    if (qty % 1 == 0) {
      return NumberFormat('#,##0').format(qty.toInt());
    }
    return NumberFormat('#,##0.##').format(qty);
  }
}
