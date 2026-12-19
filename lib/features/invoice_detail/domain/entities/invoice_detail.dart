import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../core/utils/name_initial.dart';
import '../../../home/domain/entities/invoice_status.dart';
import 'payment_record.dart';

/// One invoice as its detail screen draws it: what it was for, what was paid,
/// what is left, and the payments behind that.
///
/// This is a read model. The logic phase fills it from the repositories; the UI
/// phase fills it from sample data.
class InvoiceDetail extends Equatable {
  const InvoiceDetail({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.description,
    required this.amountMinor,
    required this.currency,
    required this.dueDate,
    required this.payments,
    this.clientWhatsapp,
    this.contractId,
    this.contractTitle,
  });

  final int id;

  /// The client the invoice belongs to, which is who its contracts come from.
  final int clientId;
  final String clientName;
  final String description;
  final int amountMinor;
  final Currency currency;

  /// Date only, in local time.
  final DateTime dueDate;

  /// The client's WhatsApp number as stored, null when the client has none.
  final String? clientWhatsapp;

  /// Newest first, the order the screen shows them in.
  final List<PaymentRecord> payments;

  /// The contract this invoice belongs to, null while it has none.
  final int? contractId;
  final String? contractTitle;

  bool get hasContract => contractId != null;

  /// Everything recorded against this invoice so far.
  int get paidMinor =>
      payments.fold(0, (sum, payment) => sum + payment.amountMinor);

  /// What the client still owes, never below zero.
  int get remainingMinor {
    final left = amountMinor - paidMinor;
    return left < 0 ? 0 : left;
  }

  bool get isPaid => remainingMinor == 0;

  /// The date of the newest payment, null while nothing was paid.
  DateTime? get paidOn => payments.isEmpty ? null : payments.first.paidOn;

  /// How much of the invoice is settled, from 0 to 100.
  int get paidPercent {
    if (amountMinor <= 0) return 100;
    return ((paidMinor * 100) / amountMinor).round().clamp(0, 100);
  }

  /// First letter of the client name, shown in the client card.
  String get initial => initialOf(clientName);

  /// Paid when nothing is left, overdue once the due date has passed, due soon
  /// otherwise.
  InvoiceStatus statusOn(DateTime today) {
    if (isPaid) return InvoiceStatus.paid;
    return dateOnly(dueDate).isBefore(dateOnly(today))
        ? InvoiceStatus.overdue
        : InvoiceStatus.dueSoon;
  }

  /// Whole days past the due date, 0 when the invoice is not overdue.
  int daysOverdueOn(DateTime today) {
    if (statusOn(today) != InvoiceStatus.overdue) return 0;
    final days = dateOnly(today).difference(dateOnly(dueDate)).inDays;
    return days < 0 ? 0 : days;
  }

  @override
  List<Object?> get props => [
    id,
    clientId,
    clientName,
    description,
    amountMinor,
    currency,
    dueDate,
    payments,
    clientWhatsapp,
    contractId,
    contractTitle,
  ];
}
