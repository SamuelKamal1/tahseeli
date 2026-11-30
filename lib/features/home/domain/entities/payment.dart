import 'package:equatable/equatable.dart';

/// One payment recorded against an invoice. An invoice can have several, so a
/// client paying in instalments is covered.
class Payment extends Equatable {
  const Payment({
    this.id,
    required this.invoiceId,
    required this.amountMinor,
    required this.paidOn,
  });

  /// Null until it is stored.
  final int? id;
  final int invoiceId;
  final int amountMinor;

  /// Date only, in local time.
  final DateTime paidOn;

  Payment copyWith({int? id}) => Payment(
    id: id ?? this.id,
    invoiceId: invoiceId,
    amountMinor: amountMinor,
    paidOn: paidOn,
  );

  @override
  List<Object?> get props => [id, invoiceId, amountMinor, paidOn];
}
