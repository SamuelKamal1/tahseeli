import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/home_invoice.dart';
import '../../domain/entities/invoice_status.dart';
import '../utils/invoice_card_text.dart';
import 'invoice_avatar.dart';
import 'invoice_status_badge.dart';
import 'record_payment_button.dart';

/// One invoice row: client, what it was for, amount and status.
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({
    super.key,
    required this.invoice,
    required this.today,
    this.onRecordPayment,
    this.onTap,
  });

  final HomeInvoice invoice;
  final DateTime today;

  /// Tapping the row, which opens the invoice detail screen. Hidden when null.
  final VoidCallback? onTap;

  /// Shown as a small action on unpaid rows. Hidden when null.
  final VoidCallback? onRecordPayment;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final radius = BorderRadius.circular(AppDimens.cardRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InvoiceAvatar(
                    initial: invoice.initial,
                    status: invoice.status,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isolate(invoice.clientName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          InvoiceCardText.subtitle(
                            invoice,
                            strings,
                            today: today,
                          ),
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MoneyText(
                        minorUnits: _shownMinor,
                        currency: invoice.currency,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.foreground,
                        ),
                      ),
                      if (invoice.isPartiallyPaid) ...[
                        const SizedBox(height: 2),
                        Text(
                          strings.paidOf(
                            MoneyFormatter.label(
                              invoice.amountMinor,
                              invoice.currency,
                              isArabic: strings.isArabic,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      InvoiceStatusBadge(
                        label: InvoiceCardText.statusLabel(
                          invoice,
                          strings,
                          today: today,
                        ),
                        status: invoice.status,
                      ),
                    ],
                  ),
                ],
              ),
              if (invoice.status != InvoiceStatus.paid &&
                  onRecordPayment != null) ...[
                const SizedBox(height: 10),
                RecordPaymentButton(
                  label: strings.recordPayment,
                  onPressed: onRecordPayment!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// A settled invoice shows its full amount; an open one shows what is left.
  int get _shownMinor => invoice.status == InvoiceStatus.paid
      ? invoice.amountMinor
      : invoice.remainingMinor;
}
