/// Turns stored minor units into the text the amount field opens with:
/// 1200000 -> "12000", 125050 -> "1250.50".
abstract final class AmountInputText {
  static String fromMinor(int minorUnits) {
    if (minorUnits % 100 == 0) return '${minorUnits ~/ 100}';
    return (minorUnits / 100).toStringAsFixed(2);
  }
}
