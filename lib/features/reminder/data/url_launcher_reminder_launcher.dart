import 'package:url_launcher/url_launcher.dart';

import '../domain/reminder_launcher.dart';
import '../domain/whatsapp_link.dart';

/// Opens WhatsApp through the phone's own link handling, so the message
/// arrives in the app the user already uses.
class UrlLauncherReminderLauncher implements ReminderLauncher {
  const UrlLauncherReminderLauncher();

  @override
  Future<bool> open({required String? whatsapp, required String message}) {
    final uri = WhatsappLink.forMessage(whatsapp: whatsapp, message: message);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
