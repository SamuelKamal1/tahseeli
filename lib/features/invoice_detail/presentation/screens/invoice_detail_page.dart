import 'package:material_ui/material_ui.dart';

import '../../../home/domain/entities/payment_draft.dart';
import '../../../home/presentation/widgets/record_payment_sheet.dart';
import '../../domain/entities/invoice_detail.dart';
import 'invoice_detail_view.dart';

/// Opens the invoice detail screen and takes the payment recorded from it.
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({
    super.key,
    required this.detail,
    required this.today,
    this.onPaymentRecorded,
  });

  final InvoiceDetail detail;
  final DateTime today;

  /// Called with what the user confirmed. Null on a settled invoice, where
  /// there is nothing left to record.
  final ValueChanged<PaymentDraft>? onPaymentRecorded;

  static Route<void> route({
    required InvoiceDetail detail,
    required DateTime today,
    ValueChanged<PaymentDraft>? onPaymentRecorded,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => InvoiceDetailPage(
        detail: detail,
        today: today,
        onPaymentRecorded: onPaymentRecorded,
      ),
    );
  }

  /// Opens the payment sheet and goes back to Home once it closes, so the
  /// payment is confirmed where the invoice list already shows it.
  Future<void> _recordPayment(BuildContext context) async {
    final record = onPaymentRecorded;
    if (record == null) return;
    final draft = await RecordPaymentSheet.show(
      context,
      clientName: detail.clientName,
      amountMinor: detail.amountMinor,
      currency: detail.currency,
      remainingMinor: detail.remainingMinor,
      today: today,
    );
    if (draft == null || !context.mounted) return;
    record(draft);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return InvoiceDetailView(
      detail: detail,
      today: today,
      onBack: () => Navigator.of(context).pop(),
      onRecordPayment: onPaymentRecorded == null
          ? null
          : () => _recordPayment(context),
    );
  }
}
