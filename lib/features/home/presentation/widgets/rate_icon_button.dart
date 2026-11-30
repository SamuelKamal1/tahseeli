import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// The settings button in the Home header: opens the USD rate sheet.
class RateIconButton extends StatelessWidget {
  const RateIconButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
  });

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(
            color: AppColors.border,
            width: AppDimens.borderWidth,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: const SizedBox(
            width: AppDimens.iconButtonSize,
            height: AppDimens.iconButtonSize,
            child: Icon(
              Icons.settings_outlined,
              size: 22,
              color: AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
