import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

/// Stores a payment against an invoice and returns it with its id, so the
/// screen can offer undo.
class RecordPayment {
  const RecordPayment(this._payments);

  final PaymentRepository _payments;

  Future<Payment> call({
    required int invoiceId,
    required int amountMinor,
    required DateTime paidOn,
  }) {
    return _payments.add(
      Payment(invoiceId: invoiceId, amountMinor: amountMinor, paidOn: paidOn),
    );
  }
}
