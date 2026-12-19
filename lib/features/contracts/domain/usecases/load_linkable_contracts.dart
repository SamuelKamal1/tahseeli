import '../entities/contract.dart';
import '../repositories/contract_repository.dart';

/// The contracts an invoice can still be linked to: the same client's, with no
/// invoice of their own yet.
class LoadLinkableContracts {
  const LoadLinkableContracts(this._contracts);

  final ContractRepository _contracts;

  Future<List<Contract>> call(int clientId) =>
      _contracts.getLinkableForClient(clientId);
}
