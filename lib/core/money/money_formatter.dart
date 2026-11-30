import 'package:intl/intl.dart';

import 'currency.dart';

/// Formats integer minor units for display: 850000 -> "8,500", 125050 ->
/// "1,250.50". Currency labels are added by MoneyText.
abstract final class MoneyFormatter {
  static String amount(int minorUnits) {
    final hasFraction = minorUnits % 100 != 0;
    final pattern = hasFraction ? '#,##0.00' : '#,##0';
    return NumberFormat(pattern, 'en').format(minorUnits / 100);
  }

  /// The amount with its currency, the way the design reads it: "8,500 ج.م" in
  /// Arabic, "EGP 8,500" in English, "$450" in both.
  static String label(
    int minorUnits,
    Currency currency, {
    required bool isArabic,
  }) {
    final number = amount(minorUnits);
    return switch (currency) {
      Currency.usd => '\$$number',
      Currency.egp => isArabic ? '$number ج.م' : 'EGP $number',
    };
  }
}
