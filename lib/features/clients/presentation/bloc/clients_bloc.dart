import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../invoice_form/domain/usecases/add_client.dart';
import '../../domain/usecases/load_clients.dart';
import 'clients_event.dart';
import 'clients_feedback.dart';
import 'clients_state.dart';

/// Owns the clients tab: loads the real clients with their dues, filters them by
/// the search text and stores a new client.
class ClientsBloc extends Bloc<ClientsEvent, ClientsState> {
  ClientsBloc({
    required this.loadClients,
    required this.addClient,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ClientsState()) {
    on<ClientsStarted>((event, emit) => _load(emit));
    // A reload keeps the current rows on screen and swaps them when the new
    // data arrives; only the first load shows the spinner.
    on<ClientsReloadRequested>((event, emit) => _reload(emit));
    on<ClientsQueryChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
    on<ClientsAddSubmitted>(_onAddSubmitted);
  }

  final LoadClients loadClients;
  final AddClient addClient;
  final DateTime Function() _now;
  int _feedbackId = 0;

  Future<void> _load(Emitter<ClientsState> emit) async {
    emit(state.copyWith(status: ClientsStatus.loading));
    try {
      final clients = await loadClients(today: _now());
      emit(state.copyWith(status: ClientsStatus.ready, clients: clients));
    } catch (_) {
      emit(state.copyWith(status: ClientsStatus.failed));
    }
  }

  Future<void> _reload(
    Emitter<ClientsState> emit, {
    ClientsFeedback? feedback,
  }) async {
    try {
      final clients = await loadClients(today: _now());
      emit(
        state.copyWith(
          status: ClientsStatus.ready,
          clients: clients,
          feedback: feedback,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: ClientsStatus.failed, feedback: feedback));
    }
  }

  Future<void> _onAddSubmitted(
    ClientsAddSubmitted event,
    Emitter<ClientsState> emit,
  ) async {
    try {
      await addClient(name: event.name);
      await _reload(
        emit,
        feedback: ClientsFeedback(
          id: ++_feedbackId,
          kind: ClientsFeedbackKind.clientAdded,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          feedback: ClientsFeedback(
            id: ++_feedbackId,
            kind: ClientsFeedbackKind.addFailed,
          ),
        ),
      );
    }
  }
}
