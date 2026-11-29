import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import 'home_invoice.dart';
import 'invoice_status.dart';

/// The headline numbers on Home.
///
/// EGP and USD never go into one figure: each total is kept per currency, and
/// the UI shows the USD line only when there is something in it. Counts include
/// every invoice whatever its currency.
class HomeSummary extends Equatable {
  const HomeSummary({
    required this.dueSoonTotalMinor,
    required this.dueSoonCount,
    required this.overdueTotalMinor,
    required this.overdueCount,
    required this.collectedThisMonthMinor,
    required this.collectedChangePercent,
    this.dueSoonUsdTotalMinor = 0,
    this.overdueUsdTotalMinor = 0,
    this.collectedThisMonthUsdMinor = 0,
  });

  final int dueSoonTotalMinor;
  final int dueSoonCount;
  final int overdueTotalMinor;
  final int overdueCount;
  final int collectedThisMonthMinor;

  /// Change against last month, or null when there is nothing to compare with.
  final int? collectedChangePercent;

  final int dueSoonUsdTotalMinor;
  final int overdueUsdTotalMinor;
  final int collectedThisMonthUsdMinor;

  factory HomeSummary.fromInvoices(
    List<HomeInvoice> invoices, {
    required DateTime now,
    required int lastMonthCollectedMinor,
  }) {
    var dueSoonTotal = 0;
    var dueSoonUsdTotal = 0;
    var dueSoonCount = 0;
    var overdueTotal = 0;
    var overdueUsdTotal = 0;
    var overdueCount = 0;
    var collected = 0;
    var collectedUsd = 0;

    for (final invoice in invoices) {
      final isEgp = invoice.currency == Currency.egp;
      switch (invoice.status) {
        case InvoiceStatus.dueSoon:
          dueSoonCount++;
          if (isEgp) {
            dueSoonTotal += invoice.amountMinor;
          } else {
            dueSoonUsdTotal += invoice.amountMinor;
          }
        case InvoiceStatus.overdue:
          overdueCount++;
          if (isEgp) {
            overdueTotal += invoice.amountMinor;
          } else {
            overdueUsdTotal += invoice.amountMinor;
          }
        case InvoiceStatus.paid:
          if (_isSameMonth(invoice.paidOn, now)) {
            if (isEgp) {
              collected += invoice.amountMinor;
            } else {
              collectedUsd += invoice.amountMinor;
            }
          }
      }
    }

    return HomeSummary(
      dueSoonTotalMinor: dueSoonTotal,
      dueSoonCount: dueSoonCount,
      overdueTotalMinor: overdueTotal,
      overdueCount: overdueCount,
      collectedThisMonthMinor: collected,
      collectedChangePercent: _changePercent(
        collected,
        lastMonthCollectedMinor,
      ),
      dueSoonUsdTotalMinor: dueSoonUsdTotal,
      overdueUsdTotalMinor: overdueUsdTotal,
      collectedThisMonthUsdMinor: collectedUsd,
    );
  }

  static bool _isSameMonth(DateTime? date, DateTime now) =>
      date != null && date.year == now.year && date.month == now.month;

  static int? _changePercent(int collected, int lastMonth) {
    if (lastMonth <= 0) return null;
    return ((collected - lastMonth) * 100 / lastMonth).round();
  }

  @override
  List<Object?> get props => [
    dueSoonTotalMinor,
    dueSoonCount,
    overdueTotalMinor,
    overdueCount,
    collectedThisMonthMinor,
    collectedChangePercent,
    dueSoonUsdTotalMinor,
    overdueUsdTotalMinor,
    collectedThisMonthUsdMinor,
  ];
}
