/// What the invoice detail screen can be asked to do.
sealed class InvoiceDetailEvent {
  const InvoiceDetailEvent();
}

/// Read the invoice, its client and its payments from the phone.
final class InvoiceDetailStarted extends InvoiceDetailEvent {
  const InvoiceDetailStarted();
}

/// Read them again, keeping what is on screen until the new data arrives.
final class InvoiceDetailReloadRequested extends InvoiceDetailEvent {
  const InvoiceDetailReloadRequested();
}

/// Record a payment the user confirmed in the sheet.
final class InvoiceDetailPaymentSubmitted extends InvoiceDetailEvent {
  const InvoiceDetailPaymentSubmitted({
    required this.amountMinor,
    required this.paidOn,
  });

  final int amountMinor;
  final DateTime paidOn;
}

/// Remove a payment the user just recorded.
final class InvoiceDetailPaymentUndoRequested extends InvoiceDetailEvent {
  const InvoiceDetailPaymentUndoRequested(this.paymentId);

  final int paymentId;
}
