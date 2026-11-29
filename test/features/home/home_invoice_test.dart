import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/home/domain/entities/home_invoice.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';

HomeInvoice invoice({
  InvoiceStatus status = InvoiceStatus.overdue,
  DateTime? dueDate,
  String clientName = 'أحمد سامي',
}) {
  return HomeInvoice(
    id: 1,
    clientName: clientName,
    description: 'Work',
    amountMinor: 100000,
    currency: Currency.egp,
    dueDate: dueDate ?? DateTime(2026, 11, 15),
    status: status,
  );
}

void main() {
  test('daysOverdue counts whole days past the due date', () {
    final row = invoice(dueDate: DateTime(2026, 11, 15));

    expect(row.daysOverdue(DateTime(2026, 11, 29, 23, 30)), 14);
  });

  test('daysOverdue is 0 for a paid or not yet due invoice', () {
    expect(
      invoice(status: InvoiceStatus.paid).daysOverdue(DateTime(2026, 11, 29)),
      0,
    );
    expect(
      invoice(
        status: InvoiceStatus.dueSoon,
        dueDate: DateTime(2026, 12, 2),
      ).daysOverdue(DateTime(2026, 11, 29)),
      0,
    );
  });

  test('initial takes the first letter of the client name', () {
    expect(invoice(clientName: 'أحمد سامي').initial, 'أ');
    expect(invoice(clientName: 'Sarah M.').initial, 'S');
    expect(invoice(clientName: '   ').initial, '?');
  });
}
