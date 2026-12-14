/// Opens the reminder in WhatsApp. Abstract so the bloc can be tested without
/// a phone.
abstract interface class ReminderLauncher {
  /// Opens the client's chat with [message] ready to send. Returns false when
  /// nothing on the phone could open it.
  Future<bool> open({required String? whatsapp, required String message});
}
