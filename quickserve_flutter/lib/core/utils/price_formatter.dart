import 'package:intl/intl.dart';

class PriceFormatter {
  PriceFormatter._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatInr(int amount) {
    return _inrFormat.format(amount);
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes mins';
    }
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (rem == 0) {
      return hours == 1 ? '1 hr' : '$hours hrs';
    }
    return '${hours}h ${rem}m';
  }
}
