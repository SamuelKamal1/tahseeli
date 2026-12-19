import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Square back button used in screen headers. Points away from the reading
/// direction: left in English, right in Arabic, as the design draws it.
///
/// [Icons.chevron_left_rounded] carries `matchTextDirection`, so the framework
/// mirrors it for Arabic. Choosing the icon by hand would flip it twice.
class BackIconButton extends StatelessWidget {
  const BackIconButton({super.key, required this.onPressed, this.tooltip});

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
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
            child: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.foreground,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
