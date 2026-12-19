import '../entities/contract_term.dart';
import '../repositories/contract_repository.dart';

/// Reads the reusable clause list the form offers.
class LoadContractTerms {
  const LoadContractTerms(this._contracts);

  final ContractRepository _contracts;

  Future<List<ContractTerm>> call() => _contracts.getTerms();
}
