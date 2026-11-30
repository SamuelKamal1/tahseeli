import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/utils/date_only.dart';
import 'invoice_status.dart';

/// One row on Home: the client-facing facts the invoice list shows.
///
/// This is a read model, not the stored invoice. The logic phase fills it from
/// the repositories; the UI phase fills it from mock data.
class HomeInvoice extends Equatable {
  const HomeInvoice({
    required this.id,
    required this.clientName,
    required this.description,
    required this.amountMinor,
    required this.currency,
    required this.dueDate,
    required this.status,
    this.paidOn,
    this.recordedPaidMinor,
  });
  final int id;
  final String clientName;
  final String description;
  final int amountMinor;
  final Currency currency;

  /// Date only, in local time.
  final DateTime dueDate;
  final InvoiceStatus status;

  /// Set when [status] is [InvoiceStatus.paid].
  final DateTime? paidOn;

  /// The paid amount as stored, null when nothing was recorded yet.
  final int? recordedPaidMinor;

  /// How much of the invoice has been paid so far. A fully paid invoice counts
  /// its whole amount even when only the status was set.
  int get paidMinor =>
      recordedPaidMinor ?? (status == InvoiceStatus.paid ? amountMinor : 0);

  /// What the client still owes. Zero once the invoice is fully paid.
  int get remainingMinor {
    final remaining = amountMinor - paidMinor;
    return remaining < 0 ? 0 : remaining;
  }

  /// Some money came in but the invoice is not settled yet.
  bool get isPartiallyPaid =>
      status != InvoiceStatus.paid && paidMinor > 0 && remainingMinor > 0;

  /// Records a payment against this invoice and keeps the status in step.
  HomeInvoice withPayment(int amountMinor, {required DateTime today}) {
    final paid = paidMinor + amountMinor;
    final remaining = paid >= this.amountMinor ? 0 : this.amountMinor - paid;
    return _copyWithPayment(
      paidMinor: paid > this.amountMinor ? this.amountMinor : paid,
      status: statusFor(
        remainingMinor: remaining,
        dueDate: dueDate,
        today: today,
      ),
      paidOn: remaining == 0 ? today : null,
    );
  }

  /// Takes back a payment, for the undo action.
  HomeInvoice withoutPayment(int amountMinor, {required DateTime today}) {
    final paid = paidMinor - amountMinor;
    final remaining = paid <= 0 ? this.amountMinor : this.amountMinor - paid;
    return _copyWithPayment(
      paidMinor: paid <= 0 ? 0 : paid,
      status: statusFor(
        remainingMinor: remaining,
        dueDate: dueDate,
        today: today,
      ),
      paidOn: null,
    );
  }

  HomeInvoice _copyWithPayment({
    required int paidMinor,
    required InvoiceStatus status,
    required DateTime? paidOn,
  }) {
    return HomeInvoice(
      id: id,
      clientName: clientName,
      description: description,
      amountMinor: amountMinor,
      currency: currency,
      dueDate: dueDate,
      status: status,
      paidOn: paidOn,
      recordedPaidMinor: paidMinor,
    );
  }

  /// Paid when nothing is left, overdue once the due date has passed, due soon
  /// otherwise.
  static InvoiceStatus statusFor({
    required int remainingMinor,
    required DateTime dueDate,
    required DateTime today,
  }) {
    if (remainingMinor <= 0) return InvoiceStatus.paid;
    final daysLeft = dateOnly(dueDate).difference(dateOnly(today)).inDays;
    return daysLeft < 0 ? InvoiceStatus.overdue : InvoiceStatus.dueSoon;
  }

  /// Whole days past the due date, 0 when the invoice is not overdue.
  int daysOverdue(DateTime today) {
    if (status != InvoiceStatus.overdue) return 0;
    final days = dateOnly(today).difference(dateOnly(dueDate)).inDays;
    return days < 0 ? 0 : days;
  }

  /// First letter of the client name, shown in the row avatar.
  String get initial {
    final trimmed = clientName.trim();
    return trimmed.isEmpty ? '?' : trimmed.substring(0, 1);
  }

  @override
  List<Object?> get props => [
    id,
    clientName,
    description,
    amountMinor,
    currency,
    dueDate,
    status,
    paidOn,
    paidMinor,
  ];
}
