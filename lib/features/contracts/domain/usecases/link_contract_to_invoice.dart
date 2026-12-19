import '../repositories/contract_repository.dart';

/// Points an existing invoice at a contract that has none yet.
class LinkContractToInvoice {
  const LinkContractToInvoice(this._contracts);

  final ContractRepository _contracts;

  Future<void> call({required int contractId, required int invoiceId}) =>
      _contracts.link(contractId: contractId, invoiceId: invoiceId);
}
