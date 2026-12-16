import '../entities/invoice.dart';

abstract interface class InvoiceRepository {
  /// Inserts when [Invoice.id] is null, otherwise updates. Returns the stored invoice.
  Future<Invoice> save(Invoice invoice);

  Future<Invoice?> getById(int id);

  /// Every stored invoice, newest first.
  Future<List<Invoice>> getAll();

  /// Removes the invoice with [id]. Its payments go with it, so callers must
  /// make sure there are none.
  Future<void> remove(int id);
}
