import '../../domain/entities/payment.dart';

abstract final class PaymentMapper {
  static Map<String, Object?> toMap(Payment payment) => {
    'invoice_id': payment.invoiceId,
    'amount_minor': payment.amountMinor,
    'paid_on': formatDate(payment.paidOn),
  };

  static Payment fromMap(Map<String, Object?> row) => Payment(
    id: row['id'] as int,
    invoiceId: row['invoice_id'] as int,
    amountMinor: row['amount_minor'] as int,
    paidOn: DateTime.parse(row['paid_on'] as String),
  );

  /// yyyy-MM-dd, so a stored day never shifts with time zones.
  static String formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
  }
}
