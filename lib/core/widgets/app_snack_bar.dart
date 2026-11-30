import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// The one bar the app uses to confirm an action or report a failure.
///
/// Dark for a success, red for an error, with an optional action such as undo.
class AppSnackBar extends StatelessWidget {
  const AppSnackBar({
    super.key,
    required this.message,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Shows the bar above the bottom of the screen, replacing any bar already up.
  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        asSnackBar(
          message: message,
          isError: isError,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      );
  }

  static SnackBar asSnackBar({
    required String message,
    bool isError = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return SnackBar(
      content: AppSnackBar(
        message: message,
        isError: isError,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      backgroundColor: isError ? AppColors.destructive : AppColors.foreground,
      shape: RoundedRectangleBorder(borderRadius: radius),
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.all(16),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = isError ? AppColors.destructive : AppColors.foreground;
    final actionColor = isError ? Colors.white : AppColors.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: 12),
            InkWell(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Text(
                  actionLabel!,
                  style: TextStyle(
                    color: actionColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
