import 'package:intl/intl.dart';

class PkrFormatter {
  static final NumberFormat _decimal = NumberFormat('#,##0', 'en_US');

  static String format(int amountPkr) {
    final prefix = amountPkr < 0 ? '-Rs ' : 'Rs ';
    return '$prefix${_decimal.format(amountPkr.abs())}';
  }

  static String compact(int amountPkr) {
    final abs = amountPkr.abs();
    final sign = amountPkr < 0 ? '-' : '';
    if (abs >= 10000000) {
      return '${sign}Rs ${(abs / 10000000).toStringAsFixed(2)} Cr';
    }
    if (abs >= 100000) {
      return '${sign}Rs ${(abs / 100000).toStringAsFixed(2)} Lac';
    }
    return format(amountPkr);
  }
}
