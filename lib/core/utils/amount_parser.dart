/// Converts between user-typed amounts ("1250.5") and integer minor units (125050).
abstract final class AmountParser {
  static final _pattern = RegExp(r'^(\d*)(?:\.(\d{0,2}))?$');

  /// Returns null when [text] is not a valid amount with at most 2 decimals.
  static int? toMinor(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    final whole = match.group(1) ?? '';
    final fraction = match.group(2) ?? '';
    if (whole.isEmpty && fraction.isEmpty) return null;
    final wholePart = whole.isEmpty ? 0 : int.parse(whole);
    final fractionPart = int.parse(fraction.padRight(2, '0'));
    return wholePart * 100 + fractionPart;
  }

  /// "125000" -> "1250", "125050" -> "1250.50".
  static String format(int minor) {
    final whole = minor ~/ 100;
    final fraction = minor % 100;
    if (fraction == 0) return '$whole';
    return '$whole.${fraction.toString().padLeft(2, '0')}';
  }
}
