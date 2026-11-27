import 'package:intl/intl.dart';

/// Formats dates for display. Arabic output keeps Latin digits, as in the design.
abstract final class AppDateFormatter {
  static String full(DateTime date, String languageCode) {
    final text = DateFormat.yMMMMd(languageCode).format(date);
    return _toLatinDigits(text);
  }

  static String _toLatinDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final index = arabicIndic.indexOf(char);
      buffer.write(index == -1 ? char : index.toString());
    }
    return buffer.toString();
  }
}
