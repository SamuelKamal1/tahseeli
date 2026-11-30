import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import 'home_invoice.dart';
import 'invoice_status.dart';

/// The headline numbers on Home.
///
/// EGP and USD never go into one figure: each total is kept per currency, and
/// the UI shows the USD card only when there is something in it. A card's count
/// follows its own currency, so "8,500 EGP · 2 invoices" counts EGP invoices
/// only. The attention count in the greeting counts every open invoice.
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

  static const empty = HomeSummary(
    dueSoonTotalMinor: 0,
    dueSoonCount: 0,
    overdueTotalMinor: 0,
    overdueCount: 0,
    collectedThisMonthMinor: 0,
    collectedChangePercent: null,
  );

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

  /// Builds the totals from the rows. What was collected is passed in, because
  /// it comes from the payments themselves, not from the invoice rows.
  factory HomeSummary.fromData({
    required List<HomeInvoice> invoices,
    required int collectedThisMonthMinor,
    required int collectedThisMonthUsdMinor,
    required int lastMonthCollectedMinor,
  }) {
    var dueSoonTotal = 0;
    var dueSoonUsdTotal = 0;
    var dueSoonCount = 0;
    var overdueTotal = 0;
    var overdueUsdTotal = 0;
    var overdueCount = 0;

    for (final invoice in invoices) {
      final isEgp = invoice.currency == Currency.egp;
      switch (invoice.status) {
        case InvoiceStatus.dueSoon:
          if (isEgp) {
            dueSoonCount++;
            dueSoonTotal += invoice.remainingMinor;
          } else {
            dueSoonUsdTotal += invoice.remainingMinor;
          }
        case InvoiceStatus.overdue:
          if (isEgp) {
            overdueCount++;
            overdueTotal += invoice.remainingMinor;
          } else {
            overdueUsdTotal += invoice.remainingMinor;
          }
        case InvoiceStatus.paid:
          break;
      }
    }

    return HomeSummary(
      dueSoonTotalMinor: dueSoonTotal,
      dueSoonCount: dueSoonCount,
      overdueTotalMinor: overdueTotal,
      overdueCount: overdueCount,
      collectedThisMonthMinor: collectedThisMonthMinor,
      collectedChangePercent: _changePercent(
        collectedThisMonthMinor,
        lastMonthCollectedMinor,
      ),
      dueSoonUsdTotalMinor: dueSoonUsdTotal,
      overdueUsdTotalMinor: overdueUsdTotal,
      collectedThisMonthUsdMinor: collectedThisMonthUsdMinor,
    );
  }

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
