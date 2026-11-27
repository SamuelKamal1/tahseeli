import 'package:equatable/equatable.dart';

import 'field_error.dart';

class InvoiceFormErrors extends Equatable {
  const InvoiceFormErrors({this.client, this.amount});

  final FieldError? client;
  final FieldError? amount;

  bool get hasAny => client != null || amount != null;

  @override
  List<Object?> get props => [client, amount];
}
