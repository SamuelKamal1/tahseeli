import 'entities/home_filter.dart';
import 'entities/home_invoice.dart';
import 'entities/invoice_sort.dart';
import 'entities/invoice_status.dart';

/// Filters and orders the Home rows. Pure, so it is cheap to test and the logic
/// phase can reuse it unchanged once real invoices arrive.
abstract final class HomeInvoiceQuery {
  static List<HomeInvoice> apply(
    List<HomeInvoice> invoices, {
    required HomeFilter filter,
    required InvoiceSort sort,
  }) {
    final visible = invoices.where(filter.matches).toList();
    visible.sort((a, b) => _compare(a, b, sort));
    return visible;
  }

  /// 0 for an invoice that still needs money, 1 once it is paid.
  static int _paidRank(HomeInvoice invoice) =>
      invoice.status == InvoiceStatus.paid ? 1 : 0;

  static int _compare(HomeInvoice a, HomeInvoice b, InvoiceSort sort) {
    switch (sort) {
      case InvoiceSort.urgency:
        final byPaid = _paidRank(a).compareTo(_paidRank(b));
        if (byPaid != 0) return byPaid;
        return a.dueDate.compareTo(b.dueDate);
      case InvoiceSort.amount:
        final byAmount = b.amountMinor.compareTo(a.amountMinor);
        return byAmount != 0 ? byAmount : a.dueDate.compareTo(b.dueDate);
      case InvoiceSort.clientName:
        final byName = a.clientName.toLowerCase().compareTo(
          b.clientName.toLowerCase(),
        );
        return byName != 0 ? byName : a.dueDate.compareTo(b.dueDate);
    }
  }
}
