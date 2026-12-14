import '../../invoice_form/domain/validation/whatsapp_validator.dart';

/// Turns a stored WhatsApp number into the wa.me address that opens the right
/// chat with the message ready.
abstract final class WhatsappLink {
  /// Digits only, the way wa.me wants them: no plus, no leading zero.
  ///
  /// A number written the local Egyptian way (01012345678) gets its country
  /// code, a number that already carries one (or a +) is kept as it is.
  static String? digits(String? whatsapp) {
    final normalized = WhatsappValidator.normalize(whatsapp);
    if (normalized == null) return null;
    final hasCountryCode = normalized.startsWith('+');
    var digits = normalized.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    if (hasCountryCode) return digits;
    if (digits.startsWith('00')) return digits.substring(2);
    if (digits.startsWith('0')) return '20${digits.substring(1)}';
    return digits;
  }

  /// Opens the client's chat when a number is known, and WhatsApp itself when
  /// it is not, so the user can pick the chat instead of hitting a dead end.
  static Uri forMessage({required String? whatsapp, required String message}) {
    final number = digits(whatsapp);
    return Uri(
      scheme: 'https',
      host: 'wa.me',
      path: number == null ? null : '/$number',
      queryParameters: {'text': message},
    );
  }
}
