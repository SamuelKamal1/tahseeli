import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/directional_chevron.dart';
import '../../../../core/widgets/field_error_text.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/form_box.dart';
import '../../domain/entities/client.dart';

class ClientPickerField extends StatelessWidget {
  const ClientPickerField({
    super.key,
    required this.selected,
    required this.onTap,
    this.errorText,
  });

  final Client? selected;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.client),
        FormBox(
          height: AppDimens.fieldHeight,
          hasError: errorText != null,
          onTap: onTap,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selected?.name ?? strings.clientHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color: selected == null
                        ? AppColors.muted
                        : AppColors.foreground,
                  ),
                ),
              ),
              const DirectionalChevron(color: AppColors.muted),
            ],
          ),
        ),
        if (errorText != null) FieldErrorText(errorText!),
      ],
    );
  }
}
