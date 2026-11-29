// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/amount_parser.dart';
import '../../../../core/utils/date_only.dart';
import '../../domain/entities/client.dart';
import '../../../../core/money/currency.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/usecases/add_client.dart';
import '../../domain/usecases/get_clients.dart';
import '../../domain/usecases/get_invoice.dart';
import '../../domain/usecases/save_invoice.dart';
import '../../domain/validation/invoice_form_errors.dart';
import '../../domain/validation/invoice_form_validator.dart';

part 'invoice_form_event.dart';
part 'invoice_form_state.dart';

/// View model of the invoice form (add and edit).
class InvoiceFormBloc extends Bloc<InvoiceFormEvent, InvoiceFormState> {
  InvoiceFormBloc({
    required GetClients getClients,
    required AddClient addClient,
    required GetInvoice getInvoice,
    required SaveInvoice saveInvoice,
    DateTime Function() now = DateTime.now,
  }) : _getClients = getClients,
       _addClient = addClient,
       _getInvoice = getInvoice,
       _saveInvoice = saveInvoice,
       _now = now,
       super(InvoiceFormState(dueDate: _defaultDueDate(now()))) {
    on<InvoiceFormStarted>(_onStarted);
    on<InvoiceFormClientSelected>(_onClientSelected);
    on<InvoiceFormClientAdded>(_onClientAdded);
    on<InvoiceFormAmountChanged>(_onAmountChanged);
    on<InvoiceFormCurrencyChanged>(_onCurrencyChanged);
    on<InvoiceFormDescriptionChanged>(_onDescriptionChanged);
    on<InvoiceFormDueDateChanged>(_onDueDateChanged);
    on<InvoiceFormAutoReminderChanged>(_onAutoReminderChanged);
    on<InvoiceFormSubmitted>(_onSubmitted);
    on<InvoiceFormReset>(_onReset);
  }

  final GetClients _getClients;
  final AddClient _addClient;
  final GetInvoice _getInvoice;
  final SaveInvoice _saveInvoice;
  final DateTime Function() _now;

  static const _defaultDueInDays = 7;

  static DateTime _defaultDueDate(DateTime now) =>
      dateOnly(now).add(const Duration(days: _defaultDueInDays));

  Future<void> _onStarted(
    InvoiceFormStarted event,
    Emitter<InvoiceFormState> emit,
  ) async {
    emit(state.copyWith(status: InvoiceFormStatus.loading));
    try {
      final clients = await _getClients();
      final invoiceId = event.invoiceId;
      if (invoiceId == null) {
        emit(state.copyWith(status: InvoiceFormStatus.ready, clients: clients));
        return;
      }
      final invoice = await _getInvoice(invoiceId);
      if (invoice == null) {
        emit(state.copyWith(status: InvoiceFormStatus.loadFailed));
        return;
      }
      emit(
        state.copyWith(
          status: InvoiceFormStatus.ready,
          clients: clients,
          selectedClient: clients
              .where((c) => c.id == invoice.clientId)
              .firstOrNull,
          amountText: AmountParser.format(invoice.amountMinor),
          currency: invoice.currency,
          description: invoice.description,
          dueDate: invoice.dueDate,
          autoReminder: invoice.autoReminder,
          invoiceId: invoice.id,
          createdAt: invoice.createdAt,
          formVersion: state.formVersion + 1,
        ),
      );
    } on Object {
      emit(state.copyWith(status: InvoiceFormStatus.loadFailed));
    }
  }

  void _onClientSelected(
    InvoiceFormClientSelected event,
    Emitter<InvoiceFormState> emit,
  ) {
    emit(
      state.copyWith(
        status: InvoiceFormStatus.ready,
        selectedClient: event.client,
      ),
    );
  }

  Future<void> _onClientAdded(
    InvoiceFormClientAdded event,
    Emitter<InvoiceFormState> emit,
  ) async {
    try {
      final client = await _addClient(
        name: event.name,
        whatsapp: event.whatsapp,
      );
      final clients = [...state.clients, client]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      emit(
        state.copyWith(
          status: InvoiceFormStatus.ready,
          clients: clients,
          selectedClient: client,
        ),
      );
    } on Object {
      emit(state.copyWith(status: InvoiceFormStatus.clientAddFailed));
    }
  }

  void _onAmountChanged(
    InvoiceFormAmountChanged event,
    Emitter<InvoiceFormState> emit,
  ) {
    emit(
      state.copyWith(status: InvoiceFormStatus.ready, amountText: event.text),
    );
  }

  void _onCurrencyChanged(
    InvoiceFormCurrencyChanged event,
    Emitter<InvoiceFormState> emit,
  ) {
    emit(
      state.copyWith(status: InvoiceFormStatus.ready, currency: event.currency),
    );
  }

  void _onDescriptionChanged(
    InvoiceFormDescriptionChanged event,
    Emitter<InvoiceFormState> emit,
  ) {
    emit(
      state.copyWith(status: InvoiceFormStatus.ready, description: event.text),
    );
  }

  void _onDueDateChanged(
    InvoiceFormDueDateChanged event,
    Emitter<InvoiceFormState> emit,
  ) {
    emit(
      state.copyWith(
        status: InvoiceFormStatus.ready,
        dueDate: dateOnly(event.date),
      ),
    );
  }

  void _onAutoReminderChanged(
    InvoiceFormAutoReminderChanged event,
    Emitter<InvoiceFormState> emit,
  ) {
    emit(
      state.copyWith(
        status: InvoiceFormStatus.ready,
        autoReminder: event.enabled,
      ),
    );
  }

  Future<void> _onSubmitted(
    InvoiceFormSubmitted event,
    Emitter<InvoiceFormState> emit,
  ) async {
    if (state.isSaving) return;
    final client = state.selectedClient;
    final amountMinor = AmountParser.toMinor(state.amountText);
    if (state.errors.hasAny || client == null || amountMinor == null) {
      emit(state.copyWith(status: InvoiceFormStatus.ready, showErrors: true));
      return;
    }
    emit(state.copyWith(status: InvoiceFormStatus.saving, showErrors: true));
    try {
      final saved = await _saveInvoice(
        Invoice(
          id: state.invoiceId,
          clientId: client.id,
          amountMinor: amountMinor,
          currency: state.currency,
          description: state.description.trim(),
          dueDate: state.dueDate,
          autoReminder: state.autoReminder,
          createdAt: state.createdAt ?? _now(),
        ),
      );
      emit(
        state.copyWith(status: InvoiceFormStatus.saved, savedInvoice: saved),
      );
    } on Object {
      emit(state.copyWith(status: InvoiceFormStatus.saveFailed));
    }
  }

  void _onReset(InvoiceFormReset event, Emitter<InvoiceFormState> emit) {
    emit(
      InvoiceFormState(
        status: InvoiceFormStatus.ready,
        clients: state.clients,
        dueDate: _defaultDueDate(_now()),
        formVersion: state.formVersion + 1,
      ),
    );
  }
}
