import '../../../home/domain/entities/home_invoice.dart';
import '../../../home/domain/entities/payment.dart';
import '../entities/invoice_detail.dart';
import '../entities/payment_record.dart';

/// Builds the detail read model from the invoice row Home shows and the
/// payments stored for it.
abstract final class InvoiceDetailMapper {
  static InvoiceDetail fromHome(
    HomeInvoice invoice,
    Iterable<Payment> payments, {
    required DateTime today,
    required int clientId,
    String? clientWhatsapp,
    int? contractId,
    String? contractTitle,
  }) {
    final records = payments
        .map(
          (payment) => PaymentRecord(
            id: payment.id,
            amountMinor: payment.amountMinor,
            paidOn: payment.paidOn,
          ),
        )
        .toList();

    // An invoice marked paid before payments were stored has no rows to show.
    // Its recorded total still has to appear, so it becomes one row dated the
    // day it was paid.
    final recorded = invoice.paidMinor;
    final rowsTotal = records.fold(0, (sum, row) => sum + row.amountMinor);
    if (recorded > rowsTotal) {
      records.add(
        PaymentRecord(
          amountMinor: recorded - rowsTotal,
          paidOn: invoice.paidOn ?? today,
        ),
      );
    }

    records.sort((a, b) => b.paidOn.compareTo(a.paidOn));
    return InvoiceDetail(
      id: invoice.id,
      clientId: clientId,
      clientName: invoice.clientName,
      description: invoice.description,
      amountMinor: invoice.amountMinor,
      currency: invoice.currency,
      dueDate: invoice.dueDate,
      payments: List.unmodifiable(records),
      clientWhatsapp: clientWhatsapp,
      contractId: contractId,
      contractTitle: contractTitle,
    );
  }
}
