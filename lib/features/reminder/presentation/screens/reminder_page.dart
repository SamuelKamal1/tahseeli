import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/reminder_draft.dart';
import 'reminder_screen.dart';

/// Opens the reminder for one invoice. Until the WhatsApp handoff lands with
/// the logic phase, sending copies the message so it can be pasted.
class ReminderPage extends StatelessWidget {
  const ReminderPage({super.key, required this.draft});

  final ReminderDraft draft;

  static Route<void> route({required ReminderDraft draft}) {
    return MaterialPageRoute<void>(builder: (_) => ReminderPage(draft: draft));
  }

  Future<void> _send(BuildContext context, String message) async {
    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    AppSnackBar.show(context, message: AppStrings.of(context).reminderCopied);
  }

  @override
  Widget build(BuildContext context) {
    return ReminderScreen(
      draft: draft,
      onSend: (message) => _send(context, message),
    );
  }
}
