import '../../../../core/money/currency.dart';
import '../../../invoice_form/domain/entities/invoice.dart';
import '../entities/home_invoice.dart';
import '../entities/invoice_status.dart';

/// Turns a stored invoice plus its payments into the row Home shows.
abstract final class HomeInvoiceMapper {
  static HomeInvoice fromInvoice({
    required Invoice invoice,
    required String clientName,
    required int paidMinor,
    required DateTime? lastPaidOn,
    required DateTime today,
  }) {
    final remaining = invoice.amountMinor - paidMinor;
    final status = HomeInvoice.statusFor(
      remainingMinor: remaining,
      dueDate: invoice.dueDate,
      today: today,
    );
    return HomeInvoice(
      id: invoice.id!,
      clientName: clientName,
      description: invoice.description,
      amountMinor: invoice.amountMinor,
      currency: invoice.currency,
      dueDate: invoice.dueDate,
      status: status,
      paidOn: status == InvoiceStatus.paid ? lastPaidOn : null,
      recordedPaidMinor: paidMinor,
    );
  }

  /// Which currency an invoice is billed in, used when summing payments.
  static Currency currencyOf(Invoice invoice) => invoice.currency;
}
