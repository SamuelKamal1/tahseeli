import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/home/domain/entities/home_invoice.dart';
import 'package:tahseeli/features/home/domain/entities/home_summary.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';

HomeInvoice invoice({
  required InvoiceStatus status,
  int amountMinor = 100000,
  Currency currency = Currency.egp,
  DateTime? paidOn,
  int dueOffsetDays = 0,
  int id = 1,
}) {
  final today = DateTime(2026, 11, 29);
  return HomeInvoice(
    id: id,
    clientName: 'Client $id',
    description: 'Work',
    amountMinor: amountMinor,
    currency: currency,
    dueDate: today.add(Duration(days: dueOffsetDays)),
    status: status,
    paidOn: paidOn,
  );
}

void main() {
  final now = DateTime(2026, 11, 29);

  test('sums and counts due soon and overdue EGP invoices separately', () {
    final summary = HomeSummary.fromInvoices(
      [
        invoice(status: InvoiceStatus.dueSoon, amountMinor: 600000, id: 1),
        invoice(status: InvoiceStatus.dueSoon, amountMinor: 250000, id: 2),
        invoice(status: InvoiceStatus.overdue, amountMinor: 1200000, id: 3),
      ],
      now: now,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.dueSoonTotalMinor, 850000);
    expect(summary.dueSoonCount, 2);
    expect(summary.overdueTotalMinor, 1200000);
    expect(summary.overdueCount, 1);
  });

  test('counts a USD invoice but leaves it out of the EGP total', () {
    final summary = HomeSummary.fromInvoices(
      [
        invoice(status: InvoiceStatus.overdue, amountMinor: 50000, id: 1),
        invoice(
          status: InvoiceStatus.overdue,
          amountMinor: 45000,
          currency: Currency.usd,
          id: 2,
        ),
      ],
      now: now,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.overdueCount, 2);
    expect(summary.overdueTotalMinor, 50000);
    expect(summary.overdueUsdTotalMinor, 45000);
  });

  test('collected counts only EGP invoices paid in the current month', () {
    final summary = HomeSummary.fromInvoices(
      [
        invoice(
          status: InvoiceStatus.paid,
          amountMinor: 975000,
          paidOn: DateTime(2026, 11, 20),
          id: 1,
        ),
        invoice(
          status: InvoiceStatus.paid,
          amountMinor: 1200000,
          paidOn: DateTime(2026, 11, 2),
          id: 2,
        ),
        // Paid last month.
        invoice(
          status: InvoiceStatus.paid,
          amountMinor: 300000,
          paidOn: DateTime(2026, 10, 28),
          id: 3,
        ),
        // Paid this month but in USD.
        invoice(
          status: InvoiceStatus.paid,
          amountMinor: 45000,
          currency: Currency.usd,
          paidOn: DateTime(2026, 11, 10),
          id: 4,
        ),
      ],
      now: now,
      lastMonthCollectedMinor: 1843200,
    );

    expect(summary.collectedThisMonthMinor, 2175000);
    expect(summary.collectedThisMonthUsdMinor, 45000);
  });

  test('change percent compares this month against last month', () {
    final summary = HomeSummary.fromInvoices(
      [
        invoice(
          status: InvoiceStatus.paid,
          amountMinor: 2175000,
          paidOn: DateTime(2026, 11, 10),
        ),
      ],
      now: now,
      lastMonthCollectedMinor: 1843200,
    );

    expect(summary.collectedChangePercent, 18);
  });

  test('change percent is null when there is no last month figure', () {
    final summary = HomeSummary.fromInvoices(
      const [],
      now: now,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.collectedChangePercent, isNull);
    expect(summary.collectedThisMonthMinor, 0);
    expect(summary.dueSoonUsdTotalMinor, 0);
    expect(summary.overdueUsdTotalMinor, 0);
    expect(summary.collectedThisMonthUsdMinor, 0);
  });
}
