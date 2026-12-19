import '../entities/contract.dart';
import '../entities/contract_draft.dart';
import '../repositories/contract_repository.dart';

/// Stores a new contract with the clauses the user picked.
class SaveContract {
  const SaveContract(this._contracts);

  final ContractRepository _contracts;

  Future<Contract> call(ContractDraft draft) => _contracts.add(draft);
}
