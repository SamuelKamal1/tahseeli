import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'dashed_border_painter.dart';

/// A tappable box drawn with a dashed outline, used for "add your own" rows.
class DashedBorderBox extends StatelessWidget {
  const DashedBorderBox({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return CustomPaint(
      foregroundPainter: const DashedBorderPainter(
        color: AppColors.border,
        radius: AppDimens.fieldRadius,
        width: AppDimens.borderWidth,
      ),
      child: Material(
        color: AppColors.card,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
