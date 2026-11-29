import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/home_invoice.dart';
import '../utils/invoice_card_text.dart';
import 'invoice_avatar.dart';
import 'invoice_status_badge.dart';

/// One invoice row: client, what it was for, amount and status.
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({super.key, required this.invoice, required this.today});

  final HomeInvoice invoice;
  final DateTime today;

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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            InvoiceAvatar(initial: invoice.initial, status: invoice.status),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoice.clientName,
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
                    InvoiceCardText.subtitle(invoice, strings, today: today),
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
                  minorUnits: invoice.amountMinor,
                  currency: invoice.currency,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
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
      ),
    );
  }
}
