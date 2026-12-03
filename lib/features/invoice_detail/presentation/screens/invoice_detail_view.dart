import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../home/domain/entities/invoice_status.dart';
import '../../../home/presentation/utils/invoice_status_style.dart';
import '../../domain/entities/invoice_detail.dart';
import '../utils/invoice_detail_text.dart';
import '../widgets/invoice_client_card.dart';
import '../widgets/invoice_detail_header.dart';
import '../widgets/invoice_remaining_card.dart';
import '../widgets/payment_history_card.dart';

/// The invoice detail screen: what is left on one invoice, the payments behind
/// that, and the client it belongs to.
class InvoiceDetailView extends StatelessWidget {
  const InvoiceDetailView({
    super.key,
    required this.detail,
    required this.today,
    required this.onBack,
    this.onEdit,
    this.onRecordPayment,
  });

  final InvoiceDetail detail;
  final DateTime today;
  final VoidCallback onBack;

  /// Tapping the edit button. Null hides it.
  final VoidCallback? onEdit;

  /// Tapping the main action. Null hides the action bar, as on a settled
  /// invoice.
  final VoidCallback? onRecordPayment;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final status = detail.statusOn(today);
    final description = detail.description.trim();
    final number = '${strings.invoice} ${isolate('#${detail.id}')}';
    final isPaid = status == InvoiceStatus.paid;
    final action = onRecordPayment;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            InvoiceDetailHeader(
              title: description.isEmpty ? number : isolate(description),
              subtitle: description.isEmpty ? null : number,
              status: status,
              statusLabel: InvoiceDetailText.statusLabel(
                detail,
                strings,
                today: today,
              ),
              onBack: onBack,
              onEdit: onEdit,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  4,
                  AppDimens.screenPadding,
                  16,
                ),
                children: [
                  InvoiceRemainingCard(
                    label: InvoiceDetailText.heroLabel(detail, strings),
                    amountMinor: isPaid
                        ? detail.amountMinor
                        : detail.remainingMinor,
                    currency: detail.currency,
                    caption: InvoiceDetailText.heroCaption(detail, strings),
                    percent: detail.paidPercent,
                    color: InvoiceStatusStyle.badgeForeground(status),
                  ),
                  const SizedBox(height: 12),
                  InvoiceClientCard(
                    initial: detail.initial,
                    clientName: detail.clientName,
                    subtitle: InvoiceDetailText.clientSubtitle(detail, strings),
                    status: status,
                  ),
                  const SizedBox(height: 12),
                  PaymentHistoryCard(
                    payments: detail.payments,
                    currency: detail.currency,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: action == null
          ? null
          : BottomActionBar(
              child: PrimaryButton(
                label: strings.recordPayment,
                icon: Icons.add_rounded,
                onPressed: action,
              ),
            ),
    );
  }
}
