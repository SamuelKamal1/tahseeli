import 'package:equatable/equatable.dart';

import '../../../invoice_form/domain/entities/client.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/contract_term.dart';
import 'contracts_feedback.dart';

enum ContractsStatus { loading, ready, failed }

class ContractsState extends Equatable {
  const ContractsState({
    this.status = ContractsStatus.loading,
    this.contracts = const [],
    this.clients = const [],
    this.terms = const [],
    this.isSaving = false,
    this.feedback,
  });

  final ContractsStatus status;
  final List<Contract> contracts;

  /// The clients the form can pick from.
  final List<Client> clients;

  /// The reusable clauses the form offers.
  final List<ContractTerm> terms;
  final bool isSaving;
  final ContractsFeedback? feedback;

  int get contractCount => contracts.length;

  ContractsState copyWith({
    ContractsStatus? status,
    List<Contract>? contracts,
    List<Client>? clients,
    List<ContractTerm>? terms,
    bool? isSaving,
    ContractsFeedback? feedback,
  }) {
    return ContractsState(
      status: status ?? this.status,
      contracts: contracts ?? this.contracts,
      clients: clients ?? this.clients,
      terms: terms ?? this.terms,
      isSaving: isSaving ?? this.isSaving,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [
    status,
    contracts,
    clients,
    terms,
    isSaving,
    feedback,
  ];
}
