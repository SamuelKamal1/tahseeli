import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Square back button used in screen headers. Points away from the reading direction.
class BackIconButton extends StatelessWidget {
  const BackIconButton({super.key, required this.onPressed, this.tooltip});

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
          onTap: onPressed,
          child: SizedBox(
            width: AppDimens.iconButtonSize,
            height: AppDimens.iconButtonSize,
            child: Icon(
              isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
              color: AppColors.foreground,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
