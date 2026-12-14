import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../data/url_launcher_reminder_launcher.dart';
import '../../domain/entities/reminder_draft.dart';
import '../../domain/entities/reminder_language.dart';
import '../bloc/reminder_bloc.dart';
import 'reminder_screen.dart';

/// Opens the reminder for one invoice and builds the bloc that writes it and
/// hands it to WhatsApp.
class ReminderPage extends StatelessWidget {
  const ReminderPage({super.key, required this.draft, this.whatsapp});

  final ReminderDraft draft;

  /// The client's WhatsApp number, null when the client has none.
  final String? whatsapp;

  static Route<void> route({required ReminderDraft draft, String? whatsapp}) {
    return MaterialPageRoute<void>(
      builder: (_) => ReminderPage(draft: draft, whatsapp: whatsapp),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Read the app language here: the bloc is created once and cannot look up
    // the localizations itself.
    final strings = AppStrings.of(context);
    return BlocProvider<ReminderBloc>(
      create: (context) => ReminderBloc(
        draft: draft,
        whatsapp: whatsapp,
        launcher: const UrlLauncherReminderLauncher(),
        language: strings.isArabic
            ? ReminderLanguage.arabic
            : ReminderLanguage.english,
      ),
      child: const ReminderScreen(),
    );
  }
}
