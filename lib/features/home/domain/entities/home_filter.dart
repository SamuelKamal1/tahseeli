import 'home_invoice.dart';
import 'invoice_status.dart';

/// The status chips above the invoice list.
enum HomeFilter {
  all(null),
  dueSoon(InvoiceStatus.dueSoon),
  overdue(InvoiceStatus.overdue),
  paid(InvoiceStatus.paid);

  const HomeFilter(this.status);

  /// The status this chip keeps, or null for "all".
  final InvoiceStatus? status;

  bool matches(HomeInvoice invoice) =>
      status == null || invoice.status == status;
}
