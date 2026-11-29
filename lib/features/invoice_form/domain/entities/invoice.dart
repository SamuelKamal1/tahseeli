import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';

/// A saved invoice. Money is stored as integer minor units (piasters or cents).
class Invoice extends Equatable {
  const Invoice({
    this.id,
    required this.clientId,
    required this.amountMinor,
    required this.currency,
    required this.description,
    required this.dueDate,
    required this.autoReminder,
    required this.createdAt,
  });

  /// Null until the invoice is stored.
  final int? id;
  final int clientId;
  final int amountMinor;
  final Currency currency;
  final String description;

  /// Date only, in local time.
  final DateTime dueDate;
  final bool autoReminder;
  final DateTime createdAt;

  Invoice copyWith({int? id}) => Invoice(
    id: id ?? this.id,
    clientId: clientId,
    amountMinor: amountMinor,
    currency: currency,
    description: description,
    dueDate: dueDate,
    autoReminder: autoReminder,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    clientId,
    amountMinor,
    currency,
    description,
    dueDate,
    autoReminder,
    createdAt,
  ];
}
