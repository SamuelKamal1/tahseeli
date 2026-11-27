import '../entities/invoice.dart';
import '../repositories/invoice_repository.dart';

class GetInvoice {
  const GetInvoice(this._repository);

  final InvoiceRepository _repository;

  Future<Invoice?> call(int id) => _repository.getById(id);
}
