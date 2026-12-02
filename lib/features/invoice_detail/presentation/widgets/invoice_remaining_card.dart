import 'package:material_ui/material_ui.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/money_text.dart';
import 'payment_progress_bar.dart';

/// The hero card: what is left, how much of the invoice that leaves, and a bar
/// showing the split between paid and remaining.
class InvoiceRemainingCard extends StatelessWidget {
  const InvoiceRemainingCard({
    super.key,
    required this.label,
    required this.amountMinor,
    required this.currency,
    required this.caption,
    required this.percent,
    required this.color,
  });

  final String label;
  final int amountMinor;
  final Currency currency;
  final String caption;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 6),
          MoneyText(
            minorUnits: amountMinor,
            currency: currency,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: PaymentProgressBar(percent: percent),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
