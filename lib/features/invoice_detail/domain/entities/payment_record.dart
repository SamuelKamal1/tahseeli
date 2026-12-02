import 'package:equatable/equatable.dart';

/// One payment recorded against an invoice, as the detail screen shows it.
class PaymentRecord extends Equatable {
  const PaymentRecord({
    this.id,
    required this.amountMinor,
    required this.paidOn,
    this.method,
  });

  /// Null for a payment that is not a stored row of its own.
  final int? id;
  final int amountMinor;

  /// Date only, in local time.
  final DateTime paidOn;

  /// How the money arrived, when it is known. Stored payments carry no method
  /// yet, so the row falls back to the plain payment label.
  final String? method;

  @override
  List<Object?> get props => [id, amountMinor, paidOn, method];
}
