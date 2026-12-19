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
}
