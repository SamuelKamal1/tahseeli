import '../entities/contract.dart';
import '../repositories/contract_repository.dart';

/// Reads every contract for the contracts tab.
class LoadContracts {
  const LoadContracts(this._contracts);

  final ContractRepository _contracts;

  Future<List<Contract>> call() => _contracts.getAll();
}
