import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/secondary_button.dart';

/// Says why an invoice that holds payments stays where it is.
class DeleteRefusedSheet extends StatelessWidget {
  const DeleteRefusedSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppSheet.show<void>(
      context,
      builder: (_) => const DeleteRefusedSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 22,
                color: AppColors.amber,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.deleteRefusedTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            strings.deleteRefusedBody,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          SecondaryButton(
            label: strings.gotIt,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
