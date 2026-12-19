import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/directional_chevron.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/form_box.dart';

/// The client the contract is with. Opens the client list when tapped.
class ContractClientField extends StatelessWidget {
  const ContractClientField({
    super.key,
    required this.clientName,
    required this.onTap,
  });

  final String? clientName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.client),
        FormBox(
          height: AppDimens.fieldHeight,
          onTap: onTap,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  clientName ?? strings.clientHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color: clientName == null
                        ? AppColors.muted
                        : AppColors.foreground,
                  ),
                ),
              ),
              const DirectionalChevron(color: AppColors.muted),
            ],
          ),
        ),
      ],
    );
  }
}
