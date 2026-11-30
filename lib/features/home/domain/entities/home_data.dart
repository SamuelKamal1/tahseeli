import 'package:equatable/equatable.dart';

import 'home_invoice.dart';

/// Everything Home needs from storage in one read.
class HomeData extends Equatable {
  const HomeData({
    required this.invoices,
    required this.collectedThisMonthMinor,
    required this.collectedThisMonthUsdMinor,
    required this.lastMonthCollectedMinor,
    this.egpPerUsd,
  });

  final List<HomeInvoice> invoices;
  final int collectedThisMonthMinor;
  final int collectedThisMonthUsdMinor;
  final int lastMonthCollectedMinor;

  /// The user's own EGP-per-USD rate, null when none is set.
  final double? egpPerUsd;

  @override
  List<Object?> get props => [
    invoices,
    collectedThisMonthMinor,
    collectedThisMonthUsdMinor,
    lastMonthCollectedMinor,
    egpPerUsd,
  ];
}
