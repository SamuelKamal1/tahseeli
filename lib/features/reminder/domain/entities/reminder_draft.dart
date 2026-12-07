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
  });

  final String clientName;
  final String description;
  final int amountMinor;
  final Currency currency;
  final DateTime dueDate;

  @override
  List<Object?> get props => [
    clientName,
    description,
    amountMinor,
    currency,
    dueDate,
  ];
}
