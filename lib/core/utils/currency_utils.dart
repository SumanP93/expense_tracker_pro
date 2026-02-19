import 'package:intl/intl.dart';

class CurrencyUtils {
  static String formatCurrency(double amount, {String currency = 'INR'}) {
    final formatter = NumberFormat.currency(symbol: getCurrencySymbol(currency), decimalDigits: 2);
    return formatter.format(amount);
  }

  static String getCurrencySymbol(String currency) {
    switch (currency) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      default:
        return currency;
    }
  }
}
