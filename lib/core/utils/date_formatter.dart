import 'package:intl/intl.dart';

/// Formats dates for display. Arabic output keeps Latin digits, as in the design.
abstract final class AppDateFormatter {
  static String full(DateTime date, String languageCode) {
    final text = DateFormat.yMMMMd(languageCode).format(date);
    return _toLatinDigits(text);
  }

  /// Short month names, as in the approved design ("30 نوف", "Nov 30").
  static const _shortArabicMonths = [
    'ينا',
    'فبر',
    'مار',
    'أبر',
    'ماي',
    'يون',
    'يول',
    'أغس',
    'سبت',
    'أكت',
    'نوف',
    'ديس',
  ];

  /// "Nov 30" in English, "30 نوف" in Arabic, Latin digits in both.
  static String short(DateTime date, String languageCode) {
    if (languageCode == 'ar') {
      return '${date.day} ${_shortArabicMonths[date.month - 1]}';
    }
    return _toLatinDigits(DateFormat.MMMd(languageCode).format(date));
  }

  /// "10:42 ص" in Arabic, "10:42 AM" in English, Latin digits in both.
  static String time(DateTime date, String languageCode) {
    return _toLatinDigits(DateFormat.jm(languageCode).format(date));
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
