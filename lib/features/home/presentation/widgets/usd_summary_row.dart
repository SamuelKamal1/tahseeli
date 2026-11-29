import 'package:material_ui/material_ui.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/money_text.dart';

/// One line in the USD card: what it is, how much in dollars, and — when the
/// user has set a rate — the EGP equivalent marked as approximate.
class UsdSummaryRow extends StatelessWidget {
  const UsdSummaryRow({
    super.key,
    required this.label,
    required this.amountMinor,
    this.egpPerUsd,
  });

  final String label;
  final int amountMinor;

  /// The user's own rate. Null means no rate is set, so nothing converted shows.
  final double? egpPerUsd;

  @override
  Widget build(BuildContext context) {
    final rate = egpPerUsd;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MoneyText(
              minorUnits: amountMinor,
              currency: Currency.usd,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.foreground,
              ),
            ),
            if (rate != null) ...[
              const SizedBox(height: 1),
              MoneyText(
                minorUnits: (amountMinor * rate).round(),
                currency: Currency.egp,
                approximate: true,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
