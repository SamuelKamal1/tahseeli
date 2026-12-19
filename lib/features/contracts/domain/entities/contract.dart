import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import 'contract_clause.dart';
import 'contract_status.dart';

/// One contract as the app knows it.
class Contract extends Equatable {
  const Contract({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.amountMinor,
    required this.currency,
    required this.status,
    required this.clauses,
  });

  final int id;
  final int clientId;

  /// Read from the client table, so a contract row never needs a second lookup.
  final String clientName;
  final String title;
  final int amountMinor;
  final Currency currency;
  final ContractStatus status;
  final List<ContractClause> clauses;

  @override
  List<Object?> get props => [
    id,
    clientId,
    clientName,
    title,
    amountMinor,
    currency,
    status,
    clauses,
  ];
}
