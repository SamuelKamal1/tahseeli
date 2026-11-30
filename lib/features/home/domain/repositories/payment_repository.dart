import '../entities/payment.dart';

abstract interface class PaymentRepository {
  /// Stores a payment and returns it with its id.
  Future<Payment> add(Payment payment);

  Future<void> remove(int id);

  /// Every payment, oldest first.
  Future<List<Payment>> getAll();
}
