import 'package:intl/intl.dart';

/// Formats integer minor units for display: 850000 -> "8,500", 125050 ->
/// "1,250.50". Currency labels are added by MoneyText.
abstract final class MoneyFormatter {
  static String amount(int minorUnits) {
    final hasFraction = minorUnits % 100 != 0;
    final pattern = hasFraction ? '#,##0.00' : '#,##0';
    return NumberFormat(pattern, 'en').format(minorUnits / 100);
  }
}
