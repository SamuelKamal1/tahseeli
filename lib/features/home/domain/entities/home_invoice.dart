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
  ];
}
