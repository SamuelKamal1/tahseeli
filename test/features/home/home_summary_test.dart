import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/home/domain/entities/home_invoice.dart';
import 'package:tahseeli/features/home/domain/entities/home_summary.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';

HomeInvoice invoice({
  required InvoiceStatus status,
  int amountMinor = 100000,
  int paidMinor = 0,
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
    recordedPaidMinor: paidMinor,
  );
}

void main() {
  test('sums and counts due soon and overdue EGP invoices separately', () {
    final summary = HomeSummary.fromData(
      invoices: [
        invoice(status: InvoiceStatus.dueSoon, amountMinor: 600000, id: 1),
        invoice(status: InvoiceStatus.dueSoon, amountMinor: 250000, id: 2),
        invoice(status: InvoiceStatus.overdue, amountMinor: 1200000, id: 3),
      ],
      collectedThisMonthMinor: 0,
      collectedThisMonthUsdMinor: 0,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.dueSoonTotalMinor, 850000);
    expect(summary.dueSoonCount, 2);
    expect(summary.overdueTotalMinor, 1200000);
    expect(summary.overdueCount, 1);
  });

  test('a USD invoice stays out of the EGP total and its count', () {
    final summary = HomeSummary.fromData(
      invoices: [
        invoice(status: InvoiceStatus.overdue, amountMinor: 50000, id: 1),
        invoice(
          status: InvoiceStatus.overdue,
          amountMinor: 45000,
          currency: Currency.usd,
          id: 2,
        ),
      ],
      collectedThisMonthMinor: 0,
      collectedThisMonthUsdMinor: 0,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.overdueCount, 1);
    expect(summary.overdueTotalMinor, 50000);
    expect(summary.overdueUsdTotalMinor, 45000);
  });

  test('an open invoice counts its remaining amount, not its full amount', () {
    final summary = HomeSummary.fromData(
      invoices: [
        invoice(
          status: InvoiceStatus.overdue,
          amountMinor: 1200000,
          paidMinor: 400000,
        ),
      ],
      collectedThisMonthMinor: 400000,
      collectedThisMonthUsdMinor: 0,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.overdueTotalMinor, 800000);
    expect(summary.overdueCount, 1);
  });

  test('collected totals come in per currency', () {
    final summary = HomeSummary.fromData(
      invoices: const [],
      collectedThisMonthMinor: 2175000,
      collectedThisMonthUsdMinor: 45000,
      lastMonthCollectedMinor: 1843200,
    );

    expect(summary.collectedThisMonthMinor, 2175000);
    expect(summary.collectedThisMonthUsdMinor, 45000);
  });

  test('change percent compares this month against last month', () {
    final summary = HomeSummary.fromData(
      invoices: const [],
      collectedThisMonthMinor: 2175000,
      collectedThisMonthUsdMinor: 0,
      lastMonthCollectedMinor: 1843200,
    );

    expect(summary.collectedChangePercent, 18);
  });

  test('change percent is null when there is no last month figure', () {
    final summary = HomeSummary.fromData(
      invoices: const [],
      collectedThisMonthMinor: 0,
      collectedThisMonthUsdMinor: 0,
      lastMonthCollectedMinor: 0,
    );

    expect(summary.collectedChangePercent, isNull);
    expect(summary.collectedThisMonthMinor, 0);
    expect(summary.dueSoonUsdTotalMinor, 0);
    expect(summary.overdueUsdTotalMinor, 0);
    expect(summary.collectedThisMonthUsdMinor, 0);
  });
}
