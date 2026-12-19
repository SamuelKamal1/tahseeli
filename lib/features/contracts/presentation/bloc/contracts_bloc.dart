import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../invoice_form/domain/usecases/add_client.dart';
import '../../../invoice_form/domain/usecases/get_clients.dart';
import '../../domain/usecases/load_contract_terms.dart';
import '../../domain/usecases/create_invoice_from_contract.dart';
import '../../domain/usecases/load_contracts.dart';
import '../../domain/usecases/save_contract.dart';
import 'contracts_event.dart';
import 'contracts_feedback.dart';
import 'contracts_state.dart';

/// Owns the contracts tab and the new-contract form: reads the stored contracts
/// with the clients and clauses the form needs, and stores a new contract.
class ContractsBloc extends Bloc<ContractsEvent, ContractsState> {
  ContractsBloc({
    required this.loadContracts,
    required this.loadTerms,
    required this.getClients,
    required this.saveContract,
    required this.addClient,
    required this.createInvoiceFromContract,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ContractsState()) {
    on<ContractsStarted>((event, emit) => _load(emit, showSpinner: true));
    on<ContractsReloadRequested>((event, emit) => _load(emit));
    on<ContractsCreateSubmitted>(_onCreate);
    on<ContractsClientAddSubmitted>(_onAddClient);
    on<ContractsInvoiceRequested>(_onInvoiceRequested);
  }

  final LoadContracts loadContracts;
  final LoadContractTerms loadTerms;
  final GetClients getClients;
  final SaveContract saveContract;
  final AddClient addClient;
  final CreateInvoiceFromContract createInvoiceFromContract;
  final DateTime Function() _now;
  int _feedbackId = 0;

  /// Reads everything the tab draws. The spinner is only for the first load, so
  /// a reload never blanks the list.
  Future<void> _load(
    Emitter<ContractsState> emit, {
    bool showSpinner = false,
    ContractsFeedback? feedback,
  }) async {
    if (showSpinner) emit(state.copyWith(status: ContractsStatus.loading));
    try {
      final contracts = await loadContracts();
      final terms = await loadTerms();
      final clients = await getClients();
      emit(
        state.copyWith(
          status: ContractsStatus.ready,
          contracts: contracts,
          terms: terms,
          clients: clients,
          isSaving: false,
          feedback: feedback,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: ContractsStatus.failed, feedback: feedback));
    }
  }

  Future<void> _onCreate(
    ContractsCreateSubmitted event,
    Emitter<ContractsState> emit,
  ) async {
    emit(state.copyWith(isSaving: true));
    try {
      final contract = await saveContract(event.draft);
      await _load(
        emit,
        feedback: ContractsFeedback(
          id: ++_feedbackId,
          kind: ContractsFeedbackKind.created,
          createdId: contract.id,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isSaving: false,
          feedback: ContractsFeedback(
            id: ++_feedbackId,
            kind: ContractsFeedbackKind.createFailed,
          ),
        ),
      );
    }
  }

  Future<void> _onAddClient(
    ContractsClientAddSubmitted event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      await addClient(name: event.name, whatsapp: event.whatsapp);
      final clients = await getClients();
      emit(state.copyWith(clients: clients));
    } catch (_) {
      emit(
        state.copyWith(
          feedback: ContractsFeedback(
            id: ++_feedbackId,
            kind: ContractsFeedbackKind.createFailed,
          ),
        ),
      );
    }
  }

  Future<void> _onInvoiceRequested(
    ContractsInvoiceRequested event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      await createInvoiceFromContract(
        event.contractId,
        today: _now(),
        dueDate: event.dueDate,
      );
      await _load(
        emit,
        feedback: ContractsFeedback(
          id: ++_feedbackId,
          kind: ContractsFeedbackKind.invoiceCreated,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          feedback: ContractsFeedback(
            id: ++_feedbackId,
            kind: ContractsFeedbackKind.invoiceFailed,
          ),
        ),
      );
    }
  }
}
