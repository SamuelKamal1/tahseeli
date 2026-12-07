import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/reminder_language.dart';

/// "معاينة الرسالة": the message as a WhatsApp bubble, so the user sees what
/// the client will read before sending it. The bubble can be tapped to write
/// the message by hand.
class MessagePreviewCard extends StatelessWidget {
  const MessagePreviewCard({
    super.key,
    required this.controller,
    required this.language,
    required this.sentAt,
    required this.isEditing,
    required this.onTapBubble,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ReminderLanguage language;

  /// The time the preview shows beside the bubble.
  final DateTime sentAt;
  final bool isEditing;
  final VoidCallback onTapBubble;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isArabicMessage = language == ReminderLanguage.arabic;
    final direction = isArabicMessage ? TextDirection.rtl : TextDirection.ltr;
    final time = AppDateFormatter.time(sentAt, isArabicMessage ? 'ar' : 'en');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.reminderPreview,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.whatsappBackground,
            borderRadius: BorderRadius.circular(AppDimens.cardRadius),
          ),
          child: Directionality(
            textDirection: direction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: isEditing ? null : onTapBubble,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    decoration: BoxDecoration(
                      color: AppColors.whatsappBubble,
                      // The tail sits on the side the message starts from.
                      borderRadius: const BorderRadiusDirectional.only(
                        topStart: Radius.circular(14),
                        topEnd: Radius.circular(14),
                        bottomStart: Radius.circular(4),
                        bottomEnd: Radius.circular(14),
                      ),
                      border: Border.all(
                        color: isEditing
                            ? AppColors.primary
                            : AppColors.whatsappBubbleBorder,
                        width: isEditing
                            ? AppDimens.borderWidth
                            : AppDimens.borderWidth,
                      ),
                    ),
                    child: isEditing
                        ? TextField(
                            controller: controller,
                            onChanged: onChanged,
                            autofocus: true,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            cursorColor: AppColors.primary,
                            style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.75,
                              color: AppColors.whatsappText,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          )
                        : Text(
                            controller.text,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.75,
                              color: AppColors.whatsappText,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.whatsappTime,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.done_all,
                          size: 13,
                          color: AppColors.whatsappTime,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
