import '../../domain/entities/contract_draft.dart';

/// What the contracts tab and its form react to.
sealed class ContractsEvent {
  const ContractsEvent();
}

/// First load, or a retry after a failed one.
class ContractsStarted extends ContractsEvent {
  const ContractsStarted();
}

/// The tab is visible again, or a contract was just stored.
class ContractsReloadRequested extends ContractsEvent {
  const ContractsReloadRequested();
}

/// The user confirmed the new-contract form.
class ContractsCreateSubmitted extends ContractsEvent {
  const ContractsCreateSubmitted(this.draft);

  final ContractDraft draft;
}

/// The user added a client from inside the form.
class ContractsClientAddSubmitted extends ContractsEvent {
  const ContractsClientAddSubmitted({required this.name, this.whatsapp});

  final String name;
  final String? whatsapp;
}

/// The user asked for the invoice this contract should produce.
class ContractsInvoiceRequested extends ContractsEvent {
  const ContractsInvoiceRequested({
    required this.contractId,
    required this.dueDate,
  });

  final int contractId;

  /// The due date the user picked for the invoice.
  final DateTime dueDate;
}
