/// Light check for WhatsApp numbers: optional "+", then 8 to 15 digits.
abstract final class WhatsappValidator {
  /// Removes spaces, dashes and brackets. Returns null for empty input.
  static String? normalize(String? input) {
    final cleaned = (input ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    return cleaned.isEmpty ? null : cleaned;
  }

  static bool isValid(String normalized) =>
      RegExp(r'^\+?\d{8,15}$').hasMatch(normalized);
}
