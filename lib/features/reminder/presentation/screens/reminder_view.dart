import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/reminder_language.dart';
import '../../domain/entities/reminder_tone.dart';
import '../widgets/auto_fill_hint_card.dart';
import '../widgets/message_edit_bar.dart';
import '../widgets/message_preview_card.dart';
import '../widgets/reminder_header.dart';
import '../widgets/reminder_language_selector.dart';
import '../widgets/reminder_tone_selector.dart';

/// The reminder screen: pick a tone and a language, read the message as the
/// client will get it, change its words if needed, then open WhatsApp with it.
class ReminderView extends StatelessWidget {
  const ReminderView({
    super.key,
    required this.tone,
    required this.language,
    required this.controller,
    required this.sentAt,
    required this.isEditing,
    required this.isEdited,
    required this.onBack,
    required this.onToneChanged,
    required this.onLanguageChanged,
    required this.onTapBubble,
    required this.onTextChanged,
    required this.onEditDone,
    required this.onRestore,
    required this.onSend,
  });

  final ReminderTone tone;
  final ReminderLanguage language;
  final TextEditingController controller;

  /// The time the preview shows beside the bubble.
  final DateTime sentAt;
  final bool isEditing;

  /// True once the user's words differ from the written message.
  final bool isEdited;
  final VoidCallback onBack;
  final ValueChanged<ReminderTone> onToneChanged;
  final ValueChanged<ReminderLanguage> onLanguageChanged;
  final VoidCallback onTapBubble;
  final ValueChanged<String> onTextChanged;
  final VoidCallback onEditDone;
  final VoidCallback onRestore;

  /// Null while the message is empty, so an empty reminder is never sent.
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ReminderHeader(onBack: onBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  4,
                  AppDimens.screenPadding,
                  16,
                ),
                children: [
                  ReminderToneSelector(tone: tone, onChanged: onToneChanged),
                  const SizedBox(height: AppDimens.fieldGap),
                  ReminderLanguageSelector(
                    language: language,
                    onChanged: onLanguageChanged,
                  ),
                  const SizedBox(height: AppDimens.fieldGap),
                  MessagePreviewCard(
                    controller: controller,
                    language: language,
                    sentAt: sentAt,
                    isEditing: isEditing,
                    onTapBubble: onTapBubble,
                    onChanged: onTextChanged,
                  ),
                  MessageEditBar(
                    isEditing: isEditing,
                    isEdited: isEdited,
                    onDone: onEditDone,
                    onRestore: onRestore,
                  ),
                  const SizedBox(height: AppDimens.fieldGap),
                  const AutoFillHintCard(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: strings.reminderOpenWhatsApp,
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: onSend,
        ),
      ),
    );
  }
}
