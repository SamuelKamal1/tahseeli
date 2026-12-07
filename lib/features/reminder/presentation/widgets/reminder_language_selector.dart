import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/segmented_choice.dart';
import '../../domain/entities/reminder_language.dart';

/// "لغة الرسالة": the reminder itself in Arabic or English.
class ReminderLanguageSelector extends StatelessWidget {
  const ReminderLanguageSelector({
    super.key,
    required this.language,
    required this.onChanged,
  });

  final ReminderLanguage language;
  final ValueChanged<ReminderLanguage> onChanged;

  static const _languages = ReminderLanguage.values;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.reminderLanguage,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 7),
        SegmentedChoice(
          labels: [strings.languageArabic, strings.languageEnglish],
          selectedIndex: _languages.indexOf(language),
          onSelected: (index) => onChanged(_languages[index]),
        ),
      ],
    );
  }
}
