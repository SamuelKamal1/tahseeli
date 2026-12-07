import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/segmented_choice.dart';
import '../../domain/entities/reminder_tone.dart';

/// "نبرة الرسالة": gentle, neutral or firm.
class ReminderToneSelector extends StatelessWidget {
  const ReminderToneSelector({
    super.key,
    required this.tone,
    required this.onChanged,
  });

  final ReminderTone tone;
  final ValueChanged<ReminderTone> onChanged;

  static const _tones = ReminderTone.values;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final labels = [strings.toneGentle, strings.toneNeutral, strings.toneFirm];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.reminderTone,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 7),
        SegmentedChoice(
          labels: labels,
          selectedIndex: _tones.indexOf(tone),
          onSelected: (index) => onChanged(_tones[index]),
        ),
      ],
    );
  }
}
