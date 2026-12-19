import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/directional_chevron.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/form_box.dart';

/// The client the contract is with. Opens the client list when tapped, and
/// stays locked when the contract is made from an invoice that owns the client.
class ContractClientField extends StatelessWidget {
  const ContractClientField({
    super.key,
    required this.clientName,
    required this.onTap,
    this.locked = false,
  });

  final String? clientName;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.client),
        FormBox(
          height: AppDimens.fieldHeight,
          onTap: locked ? null : onTap,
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
              if (!locked) const DirectionalChevron(color: AppColors.muted),
            ],
          ),
        ),
      ],
    );
  }
}
