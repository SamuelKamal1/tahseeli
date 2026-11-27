import '../entities/invoice.dart';

abstract interface class InvoiceRepository {
  /// Inserts when [Invoice.id] is null, otherwise updates. Returns the stored invoice.
  Future<Invoice> save(Invoice invoice);

  Future<Invoice?> getById(int id);
}
