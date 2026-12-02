import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/payment_record.dart';

/// One payment: what it was, when it came in and how much.
class PaymentRow extends StatelessWidget {
  const PaymentRow({
    super.key,
    required this.payment,
    required this.currency,
    required this.label,
  });

  final PaymentRecord payment;
  final Currency currency;
  final String label;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final amount = MoneyFormatter.label(
      payment.amountMinor,
      currency,
      isArabic: strings.isArabic,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.greenBg,
              borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 20,
              color: AppColors.greenText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppDateFormatter.full(
                    payment.paidOn,
                    strings.locale.languageCode,
                  ),
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '+$amount',
            maxLines: 1,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.greenText,
            ),
          ),
        ],
      ),
    );
  }
}
