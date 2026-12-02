import '../../../../core/money/currency.dart';
import '../../../../core/utils/date_only.dart';
import '../../../invoice_form/domain/entities/invoice.dart';
import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../../../home/domain/repositories/payment_repository.dart';
import '../entities/client_summary.dart';

/// Reads clients, invoices and payments and builds the rows the clients tab
/// draws: how many invoices are still open, whether any of them is overdue, and
/// what is left to collect in each currency.
class LoadClients {
  const LoadClients({
    required this.clientRepository,
    required this.invoiceRepository,
    required this.paymentRepository,
  });

  final ClientRepository clientRepository;
  final InvoiceRepository invoiceRepository;
  final PaymentRepository paymentRepository;

  Future<List<ClientSummary>> call({required DateTime today}) async {
    final clients = await clientRepository.getAll();
    final invoices = await invoiceRepository.getAll();
    final payments = await paymentRepository.getAll();

    final paidByInvoice = <int, int>{};
    for (final payment in payments) {
      paidByInvoice.update(
        payment.invoiceId,
        (value) => value + payment.amountMinor,
        ifAbsent: () => payment.amountMinor,
      );
    }

    final openByClient = <int, List<Invoice>>{};
    for (final invoice in invoices) {
      final paid = paidByInvoice[invoice.id] ?? 0;
      // A settled invoice is not a due, so it never reaches a row.
      if (paid >= invoice.amountMinor) continue;
      openByClient.putIfAbsent(invoice.clientId, () => []).add(invoice);
    }

    final todayDate = dateOnly(today);
    return [
      for (final client in clients)
        _summaryFor(
          client.id,
          client.name,
          openByClient[client.id] ?? const [],
          paidByInvoice,
          todayDate,
        ),
    ];
  }

  ClientSummary _summaryFor(
    int id,
    String name,
    List<Invoice> openInvoices,
    Map<int, int> paidByInvoice,
    DateTime today,
  ) {
    var egpMinor = 0;
    var usdMinor = 0;
    var hasOverdue = false;
    for (final invoice in openInvoices) {
      final remaining = invoice.amountMinor - (paidByInvoice[invoice.id] ?? 0);
      if (invoice.currency == Currency.usd) {
        usdMinor += remaining;
      } else {
        egpMinor += remaining;
      }
      if (dateOnly(invoice.dueDate).isBefore(today)) hasOverdue = true;
    }
    return ClientSummary(
      id: id,
      name: name,
      openInvoiceCount: openInvoices.length,
      hasOverdue: hasOverdue,
      outstandingEgpMinor: egpMinor,
      outstandingUsdMinor: usdMinor,
    );
  }
}
