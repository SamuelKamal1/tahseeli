import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/form_box.dart';

class DueDateField extends StatelessWidget {
  const DueDateField({super.key, required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.dueDate),
        FormBox(
          height: AppDimens.fieldHeight,
          onTap: onTap,
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 22,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Text(
                AppDateFormatter.full(date, strings.locale.languageCode),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.foreground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
