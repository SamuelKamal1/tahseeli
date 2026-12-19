import '../entities/contract.dart';
import '../entities/contract_draft.dart';
import '../entities/contract_term.dart';

/// Stores contracts and the reusable clause list.
abstract interface class ContractRepository {
  /// Every contract, newest first, with its clauses.
  Future<List<Contract>> getAll();

  /// Stores a contract and its clauses, and returns it with its id.
  Future<Contract> add(ContractDraft draft);

  /// The reusable clauses the form offers, suggestions first.
  Future<List<ContractTerm>> getTerms();

  /// One contract, or null when it is gone.
  Future<Contract?> getById(int id);

  /// The contracts of [clientId] that have no invoice yet, newest first.
  Future<List<Contract>> getLinkableForClient(int clientId);

  /// The contract an invoice belongs to, or null when the invoice has none.
  Future<Contract?> getForInvoice(int invoiceId);

  /// Points [invoiceId] at [contractId]. One invoice per contract, so this
  /// refuses when either side is already linked.
  Future<void> link({required int contractId, required int invoiceId});
}
