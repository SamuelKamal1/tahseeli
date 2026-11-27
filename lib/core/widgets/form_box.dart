import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// White rounded box with the design's soft border. Base for inputs and tiles.
class FormBox extends StatelessWidget {
  const FormBox({
    super.key,
    required this.child,
    this.onTap,
    this.height,
    this.hasError = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double? height;
  final bool hasError;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: hasError ? AppColors.destructive : AppColors.border,
          width: AppDimens.borderWidth,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          height: height,
          padding: padding,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ),
    );
  }
}
