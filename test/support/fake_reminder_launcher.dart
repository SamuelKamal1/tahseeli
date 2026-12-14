import 'package:tahseeli/features/reminder/domain/reminder_launcher.dart';

/// Records what the reminder asked to open, and answers with a fixed result.
class FakeReminderLauncher implements ReminderLauncher {
  FakeReminderLauncher({this.result = true, this.throws = false});

  /// What [open] returns, so a test can play the "nothing could open it" case.
  bool result;

  /// When true, [open] throws instead of answering.
  bool throws;

  final List<({String? whatsapp, String message})> opened = [];

  @override
  Future<bool> open({
    required String? whatsapp,
    required String message,
  }) async {
    opened.add((whatsapp: whatsapp, message: message));
    if (throws) throw StateError('no app');
    return result;
  }
}
