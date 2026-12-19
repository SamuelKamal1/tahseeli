import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// The square + button a tab header uses to add something new.
class AddIconButton extends StatelessWidget {
  const AddIconButton({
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
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: const SizedBox(
            width: AppDimens.iconButtonSize,
            height: AppDimens.iconButtonSize,
            child: Icon(Icons.add_rounded, color: AppColors.primary, size: 22),
          ),
        ),
      ),
    );
  }
}
