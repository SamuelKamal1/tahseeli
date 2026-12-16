import '../../../home/domain/repositories/payment_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../delete_invoice_result.dart';

/// Deletes an invoice, but only while nothing has been paid against it.
///
/// A paid invoice is a record of money that came in, so it is kept: the rule
/// lives here, in the model, and every screen that deletes goes through it.
class DeleteInvoice {
  const DeleteInvoice({
    required InvoiceRepository invoiceRepository,
    required PaymentRepository paymentRepository,
  }) : _invoices = invoiceRepository,
       _payments = paymentRepository;

  final InvoiceRepository _invoices;
  final PaymentRepository _payments;

  Future<DeleteInvoiceResult> call(int invoiceId) async {
    final payments = await _payments.getAll();
    final hasPayments = payments.any(
      (payment) => payment.invoiceId == invoiceId,
    );
    if (hasPayments) {
      return const InvoiceDeleteRefused(InvoiceDeleteRefusal.hasPayments);
    }
    await _invoices.remove(invoiceId);
    return const InvoiceDeleted();
  }
}
