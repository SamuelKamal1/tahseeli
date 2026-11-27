import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class SaveInvoice {
  const SaveInvoice(this._repository);

  final InvoiceRepository _repository;

  /// Throws [ArgumentError] when the amount is not positive.
  Future<Invoice> call(Invoice invoice) {
    if (invoice.amountMinor <= 0) {
      throw ArgumentError('Amount must be positive');
    }
    return _repository.save(invoice);
  }
}
