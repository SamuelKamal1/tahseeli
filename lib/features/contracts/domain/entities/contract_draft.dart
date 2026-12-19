import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import 'contract_clause.dart';

/// What the form collects before a contract is stored.
class ContractDraft extends Equatable {
  const ContractDraft({
    required this.clientId,
    required this.title,
    required this.amountMinor,
    required this.currency,
    required this.clauses,
  });

  final int clientId;
  final String title;
  final int amountMinor;
  final Currency currency;
  final List<ContractClause> clauses;

  @override
  List<Object?> get props => [clientId, title, amountMinor, currency, clauses];
}
