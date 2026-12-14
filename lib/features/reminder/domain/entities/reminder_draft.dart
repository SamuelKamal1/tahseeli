import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';

/// The invoice facts the reminder fills into its message.
class ReminderDraft extends Equatable {
  const ReminderDraft({
    required this.clientName,
    required this.description,
    required this.amountMinor,
    required this.currency,
    required this.dueDate,
    this.paidMinor = 0,
  });

  final String clientName;
  final String description;

  /// The invoice total.
  final int amountMinor;

  /// What has already been paid against it.
  final int paidMinor;
  final Currency currency;
  final DateTime dueDate;

  /// What is still owed, never below zero.
  int get remainingMinor {
    final left = amountMinor - paidMinor;
    return left < 0 ? 0 : left;
  }

  /// True once something has been paid, which is when the message says what
  /// was paid and what is left.
  bool get hasPayment => paidMinor > 0;

  @override
  List<Object?> get props => [
    clientName,
    description,
    amountMinor,
    paidMinor,
    currency,
    dueDate,
  ];
}
