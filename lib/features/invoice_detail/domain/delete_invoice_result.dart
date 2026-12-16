/// Why an invoice was not deleted. The model decides this, not the screen, so
/// no path can remove an invoice that holds a payment record.
enum InvoiceDeleteRefusal { hasPayments }

/// What happened when the user asked to delete an invoice.
sealed class DeleteInvoiceResult {
  const DeleteInvoiceResult();
}

final class InvoiceDeleted extends DeleteInvoiceResult {
  const InvoiceDeleted();
}

final class InvoiceDeleteRefused extends DeleteInvoiceResult {
  const InvoiceDeleteRefused(this.reason);

  final InvoiceDeleteRefusal reason;
}
