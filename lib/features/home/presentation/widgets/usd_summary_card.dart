import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import 'usd_summary_row.dart';

/// Dollar figures in their own card under the EGP cards. Rows with nothing in
/// them are left out, and the whole card is not built when every figure is 0.
class UsdSummaryCard extends StatelessWidget {
  const UsdSummaryCard({
    super.key,
    required this.dueSoonMinor,
    required this.overdueMinor,
    required this.collectedThisMonthMinor,
    this.egpPerUsd,
  });

  final int dueSoonMinor;
  final int overdueMinor;
  final int collectedThisMonthMinor;

  /// The user's own rate from settings. Null means nothing converted shows.
  final double? egpPerUsd;

  static bool hasAmounts({
    required int dueSoonMinor,
    required int overdueMinor,
    required int collectedThisMonthMinor,
  }) => dueSoonMinor > 0 || overdueMinor > 0 || collectedThisMonthMinor > 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final rows = <Widget>[
      if (dueSoonMinor > 0)
        UsdSummaryRow(
          label: strings.dueSoon,
          amountMinor: dueSoonMinor,
          egpPerUsd: egpPerUsd,
        ),
      if (overdueMinor > 0)
        UsdSummaryRow(
          label: strings.overdue,
          amountMinor: overdueMinor,
          egpPerUsd: egpPerUsd,
        ),
      if (collectedThisMonthMinor > 0)
        UsdSummaryRow(
          label: strings.collectedThisMonth,
          amountMinor: collectedThisMonthMinor,
          egpPerUsd: egpPerUsd,
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.attach_money_rounded,
                size: 16,
                color: AppColors.greenText,
              ),
              const SizedBox(width: 5),
              Text(
                strings.usdCardTitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            rows[index],
          ],
        ],
      ),
    );
  }
}
