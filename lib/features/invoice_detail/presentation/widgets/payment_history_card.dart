import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/payment_record.dart';
import '../utils/invoice_detail_text.dart';
import 'payment_row.dart';
import 'payments_empty_view.dart';

/// The payments recorded against the invoice, newest first.
class PaymentHistoryCard extends StatelessWidget {
  const PaymentHistoryCard({
    super.key,
    required this.payments,
    required this.currency,
  });

  final List<PaymentRecord> payments;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: payments.isEmpty
          ? const PaymentsEmptyView()
          : Column(
              children: [
                for (var index = 0; index < payments.length; index++) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  PaymentRow(
                    payment: payments[index],
                    currency: currency,
                    label: InvoiceDetailText.paymentLabel(
                      payments[index],
                      strings,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
