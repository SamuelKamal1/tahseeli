import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Small pill on an unpaid invoice row: opens the payment sheet.
class RecordPaymentButton extends StatelessWidget {
  const RecordPaymentButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Material(
      color: AppColors.greenBg,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: AppColors.greenText,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.greenText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
