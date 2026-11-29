import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/home_summary.dart';
import 'collected_this_month_card.dart';
import 'summary_stat_card.dart';
import 'usd_summary_card.dart';

/// The three headline cards at the top of Home.
class HomeSummarySection extends StatelessWidget {
  const HomeSummarySection({super.key, required this.summary, this.egpPerUsd});

  final HomeSummary summary;

  /// The user's own EGP-per-USD rate. Null until settings provide one.
  final double? egpPerUsd;

  static const _valueStyle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SummaryStatCard(
                  label: strings.dueSoon,
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.amber,
                  value: MoneyText(
                    minorUnits: summary.dueSoonTotalMinor,
                    currency: Currency.egp,
                    style: _valueStyle.copyWith(color: AppColors.amber),
                  ),
                  caption: strings.invoiceCount(summary.dueSoonCount),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SummaryStatCard(
                  label: strings.overdue,
                  icon: Icons.notifications_active_rounded,
                  color: AppColors.destructive,
                  value: MoneyText(
                    minorUnits: summary.overdueTotalMinor,
                    currency: Currency.egp,
                    style: _valueStyle.copyWith(color: AppColors.destructive),
                  ),
                  caption: strings.invoiceCount(summary.overdueCount),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CollectedThisMonthCard(
          value: MoneyText(
            minorUnits: summary.collectedThisMonthMinor,
            currency: Currency.egp,
            style: _valueStyle.copyWith(color: AppColors.greenText),
          ),
          changePercent: summary.collectedChangePercent,
        ),
        if (UsdSummaryCard.hasAmounts(
          dueSoonMinor: summary.dueSoonUsdTotalMinor,
          overdueMinor: summary.overdueUsdTotalMinor,
          collectedThisMonthMinor: summary.collectedThisMonthUsdMinor,
        )) ...[
          const SizedBox(height: 12),
          UsdSummaryCard(
            dueSoonMinor: summary.dueSoonUsdTotalMinor,
            overdueMinor: summary.overdueUsdTotalMinor,
            collectedThisMonthMinor: summary.collectedThisMonthUsdMinor,
            egpPerUsd: egpPerUsd,
          ),
        ],
      ],
    );
  }
}
