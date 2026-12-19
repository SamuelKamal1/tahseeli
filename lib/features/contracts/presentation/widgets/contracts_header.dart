import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/add_icon_button.dart';

/// "العقود" with how many there are, plus the new-contract button.
class ContractsHeader extends StatelessWidget {
  const ContractsHeader({
    super.key,
    required this.contractCount,
    required this.onNewContract,
  });

  final int contractCount;
  final VoidCallback onNewContract;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.contractsTab,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                // With no contracts the empty view already says so.
                if (contractCount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    strings.contractCount(contractCount),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          AddIconButton(onPressed: onNewContract, tooltip: strings.newContract),
        ],
      ),
    );
  }
}
