import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import 'change_badge.dart';

/// Full width card: what was collected this month, with the change badge.
class CollectedThisMonthCard extends StatelessWidget {
  const CollectedThisMonthCard({
    super.key,
    required this.value,
    this.changePercent,
  });

  final Widget value;
  final int? changePercent;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 16,
                      color: AppColors.greenText,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        strings.collectedThisMonth,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                value,
              ],
            ),
          ),
          if (changePercent != null) ...[
            const SizedBox(width: 8),
            ChangeBadge(percent: changePercent!),
          ],
        ],
      ),
    );
  }
}
