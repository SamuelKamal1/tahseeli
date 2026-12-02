import 'package:equatable/equatable.dart';

/// What the payment sheet hands back: how much was paid and on which day.
class PaymentDraft extends Equatable {
  const PaymentDraft({required this.amountMinor, required this.paidOn});

  final int amountMinor;

  /// Date only, in local time.
  final DateTime paidOn;

  @override
  List<Object?> get props => [amountMinor, paidOn];
}
