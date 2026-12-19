import '../../../invoice_form/domain/entities/invoice.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../repositories/contract_repository.dart';

/// Turns a contract into the one invoice it is allowed to have, carrying the
/// client, the title, the amount and the currency across.
///
/// The due date is the user's to pick when he asks for the invoice.
class CreateInvoiceFromContract {
  const CreateInvoiceFromContract({
    required ContractRepository contractRepository,
    required InvoiceRepository invoiceRepository,
  }) : _contracts = contractRepository,
       _invoices = invoiceRepository;

  final ContractRepository _contracts;
  final InvoiceRepository _invoices;

  Future<Invoice> call(
    int contractId, {
    required DateTime today,
    required DateTime dueDate,
  }) async {
    final contract = await _contracts.getById(contractId);
    if (contract == null) {
      throw StateError('Contract $contractId is not stored');
    }
    if (contract.hasInvoice) {
      throw StateError('This contract already has an invoice');
    }
    final invoice = await _invoices.save(
      Invoice(
        clientId: contract.clientId,
        amountMinor: contract.amountMinor,
        currency: contract.currency,
        description: contract.title,
        dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
        autoReminder: true,
        createdAt: today,
      ),
    );
    await _contracts.link(contractId: contract.id, invoiceId: invoice.id!);
    return invoice;
  }
}
