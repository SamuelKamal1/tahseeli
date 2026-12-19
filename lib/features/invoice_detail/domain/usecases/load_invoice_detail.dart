import '../../../contracts/domain/repositories/contract_repository.dart';
import '../../../home/domain/mappers/home_invoice_mapper.dart';
import '../../../home/domain/repositories/payment_repository.dart';
import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../entities/invoice_detail.dart';
import '../mappers/invoice_detail_mapper.dart';

/// Reads one invoice with its client and the payments recorded against it.
class LoadInvoiceDetail {
  const LoadInvoiceDetail({
    required InvoiceRepository invoiceRepository,
    required ClientRepository clientRepository,
    required PaymentRepository paymentRepository,
    required ContractRepository contractRepository,
  }) : _invoices = invoiceRepository,
       _clients = clientRepository,
       _payments = paymentRepository,
       _contracts = contractRepository;

  final InvoiceRepository _invoices;
  final ClientRepository _clients;
  final PaymentRepository _payments;
  final ContractRepository _contracts;

  /// Throws when the invoice is no longer stored, so the screen can say the
  /// load failed instead of showing an empty invoice.
  Future<InvoiceDetail> call(int invoiceId, {required DateTime today}) async {
    final invoice = await _invoices.getById(invoiceId);
    if (invoice == null) {
      throw StateError('Invoice $invoiceId is not stored');
    }

    final client = await _clients.getById(invoice.clientId);
    final clientName = client?.name ?? '';

    final payments = (await _payments.getAll())
        .where((payment) => payment.invoiceId == invoiceId)
        .toList();
    final paidMinor = payments.fold(
      0,
      (sum, payment) => sum + payment.amountMinor,
    );
    DateTime? lastPaidOn;
    for (final payment in payments) {
      if (lastPaidOn == null || payment.paidOn.isAfter(lastPaidOn)) {
        lastPaidOn = payment.paidOn;
      }
    }

    // The same row Home shows, so both screens agree on the status, the paid
    // total and the remaining amount.
    final row = HomeInvoiceMapper.fromInvoice(
      invoice: invoice,
      clientName: clientName,
      paidMinor: paidMinor,
      lastPaidOn: lastPaidOn,
      today: today,
    );
    final contract = await _contracts.getForInvoice(invoiceId);
    return InvoiceDetailMapper.fromHome(
      row,
      payments,
      today: today,
      clientId: invoice.clientId,
      clientWhatsapp: client?.whatsapp,
      contractId: contract?.id,
      contractTitle: contract?.title,
    );
  }
}
