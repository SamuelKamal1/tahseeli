import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/dashed_border_box.dart';

/// "شرط خاص بيك (عربي + إنجليزي)": adds a clause the user writes himself.
class ContractCustomTermButton extends StatelessWidget {
  const ContractCustomTermButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return DashedBorderBox(
      onTap: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.add_rounded, size: 20, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              strings.contractCustomTerm,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
