import '../../domain/entities/home_filter.dart';
import '../../domain/entities/invoice_sort.dart';

sealed class HomeEvent {
  const HomeEvent();
}

/// First load, or a reload after something changed elsewhere.
class HomeStarted extends HomeEvent {
  const HomeStarted();
}

class HomeReloadRequested extends HomeEvent {
  const HomeReloadRequested();
}

class HomeFilterChanged extends HomeEvent {
  const HomeFilterChanged(this.filter);

  final HomeFilter filter;
}

class HomeSortChanged extends HomeEvent {
  const HomeSortChanged(this.sort);

  final InvoiceSort sort;
}

/// The user confirmed a payment in the sheet.
class HomePaymentSubmitted extends HomeEvent {
  const HomePaymentSubmitted({
    required this.invoiceId,
    required this.amountMinor,
    required this.paidOn,
  });

  final int invoiceId;
  final int amountMinor;
  final DateTime paidOn;
}

/// The user tapped undo on the payment message.
class HomePaymentUndoRequested extends HomeEvent {
  const HomePaymentUndoRequested(this.paymentId);

  final int paymentId;
}

/// The user saved a new USD rate, or null to clear it.
class HomeRateSubmitted extends HomeEvent {
  const HomeRateSubmitted(this.egpPerUsd);

  final double? egpPerUsd;
}
