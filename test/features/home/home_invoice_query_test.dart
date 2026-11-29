import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/home/domain/entities/home_filter.dart';
import 'package:tahseeli/features/home/domain/entities/home_invoice.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_sort.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';
import 'package:tahseeli/features/home/domain/home_invoice_query.dart';

HomeInvoice invoice({
  required int id,
  required InvoiceStatus status,
  required String clientName,
  int amountMinor = 100000,
  int dueDay = 20,
}) {
  return HomeInvoice(
    id: id,
    clientName: clientName,
    description: 'Work',
    amountMinor: amountMinor,
    currency: Currency.egp,
    dueDate: DateTime(2026, 11, dueDay),
    status: status,
  );
}

void main() {
  final invoices = [
    invoice(
      id: 1,
      status: InvoiceStatus.paid,
      clientName: 'ب',
      amountMinor: 900000,
      dueDay: 10,
    ),
    invoice(
      id: 2,
      status: InvoiceStatus.overdue,
      clientName: 'أ',
      amountMinor: 100000,
      dueDay: 15,
    ),
    invoice(
      id: 3,
      status: InvoiceStatus.dueSoon,
      clientName: 'C',
      amountMinor: 500000,
      dueDay: 25,
    ),
  ];

  test('all keeps every invoice', () {
    final visible = HomeInvoiceQuery.apply(
      invoices,
      filter: HomeFilter.all,
      sort: InvoiceSort.urgency,
    );

    expect(visible, hasLength(3));
  });

  test('a status chip keeps only that status', () {
    final visible = HomeInvoiceQuery.apply(
      invoices,
      filter: HomeFilter.overdue,
      sort: InvoiceSort.urgency,
    );

    expect(visible.map((i) => i.id), [2]);
  });

  test('urgency sort keeps unpaid first and paid last', () {
    final visible = HomeInvoiceQuery.apply(
      invoices,
      filter: HomeFilter.all,
      sort: InvoiceSort.urgency,
    );

    expect(visible.map((i) => i.id), [2, 3, 1]);
  });

  test('amount sort puts the largest first', () {
    final visible = HomeInvoiceQuery.apply(
      invoices,
      filter: HomeFilter.all,
      sort: InvoiceSort.amount,
    );

    expect(visible.map((i) => i.id), [1, 3, 2]);
  });

  test('client name sort is alphabetical', () {
    final visible = HomeInvoiceQuery.apply(
      invoices,
      filter: HomeFilter.all,
      sort: InvoiceSort.clientName,
    );

    expect(visible.map((i) => i.id), [3, 2, 1]);
  });
}
