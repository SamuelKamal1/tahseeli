import '../repositories/payment_repository.dart';

/// Removes a payment the user just recorded.
class UndoPayment {
  const UndoPayment(this._payments);

  final PaymentRepository _payments;

  Future<void> call(int paymentId) => _payments.remove(paymentId);
}
