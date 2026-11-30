import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/money/currency.dart';
import '../../domain/entities/home_data.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/invoice_status.dart';
import '../../domain/usecases/load_home_data.dart';
import '../../domain/usecases/record_payment.dart';
import '../../domain/usecases/save_usd_rate.dart';
import '../../domain/usecases/undo_payment.dart';
import 'home_event.dart';
import 'home_feedback.dart';
import 'home_state.dart';

/// Owns Home: loads the real invoices and payments, records payments, undoes
/// them and keeps the USD rate.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this.loadHomeData,
    required this.recordPayment,
    required this.undoPayment,
    required this.saveUsdRate,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const HomeState()) {
    on<HomeStarted>((event, emit) => _load(emit));
    // A reload keeps the current list on screen and swaps it when the new data
    // arrives; only the first load shows the spinner.
    on<HomeReloadRequested>((event, emit) => _reload(emit));
    on<HomeFilterChanged>(
      (event, emit) => emit(state.copyWith(filter: event.filter)),
    );
    on<HomeSortChanged>(
      (event, emit) => emit(state.copyWith(sort: event.sort)),
    );
    on<HomePaymentSubmitted>(_onPaymentSubmitted);
    on<HomePaymentUndoRequested>(_onPaymentUndo);
    on<HomeRateSubmitted>(_onRateSubmitted);
  }

  final LoadHomeData loadHomeData;
  final RecordPayment recordPayment;
  final UndoPayment undoPayment;
  final SaveUsdRate saveUsdRate;
  final DateTime Function() _now;
  int _feedbackId = 0;

  Future<void> _load(Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final data = await loadHomeData(today: _now());
      emit(_stateFrom(data));
    } catch (_) {
      emit(state.copyWith(status: HomeStatus.failed));
    }
  }

  HomeState _stateFrom(HomeData data, {HomeFeedback? feedback}) {
    return state.copyWith(
      status: HomeStatus.ready,
      invoices: data.invoices,
      summary: HomeSummary.fromData(
        invoices: data.invoices,
        collectedThisMonthMinor: data.collectedThisMonthMinor,
        collectedThisMonthUsdMinor: data.collectedThisMonthUsdMinor,
        lastMonthCollectedMinor: data.lastMonthCollectedMinor,
      ),
      attentionCount: data.invoices
          .where((invoice) => invoice.status != InvoiceStatus.paid)
          .length,
      egpPerUsd: data.egpPerUsd,
      clearRate: data.egpPerUsd == null,
      feedback: feedback ?? state.feedback,
    );
  }

  Future<void> _reload(
    Emitter<HomeState> emit, {
    HomeFeedback? feedback,
  }) async {
    try {
      final data = await loadHomeData(today: _now());
      emit(_stateFrom(data, feedback: feedback));
    } catch (_) {
      emit(state.copyWith(status: HomeStatus.failed, feedback: feedback));
    }
  }

  Future<void> _onPaymentSubmitted(
    HomePaymentSubmitted event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final payment = await recordPayment(
        invoiceId: event.invoiceId,
        amountMinor: event.amountMinor,
        paidOn: event.paidOn,
      );
      await _reload(
        emit,
        feedback: HomeFeedback(
          id: ++_feedbackId,
          kind: HomeFeedbackKind.paymentRecorded,
          amountMinor: event.amountMinor,
          currency: _currencyOf(event.invoiceId),
          paymentId: payment.id,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          feedback: HomeFeedback(
            id: ++_feedbackId,
            kind: HomeFeedbackKind.paymentFailed,
          ),
        ),
      );
    }
  }

  Future<void> _onPaymentUndo(
    HomePaymentUndoRequested event,
    Emitter<HomeState> emit,
  ) async {
    try {
      await undoPayment(event.paymentId);
      await _reload(emit);
    } catch (_) {
      emit(
        state.copyWith(
          feedback: HomeFeedback(
            id: ++_feedbackId,
            kind: HomeFeedbackKind.paymentFailed,
          ),
        ),
      );
    }
  }

  Future<void> _onRateSubmitted(
    HomeRateSubmitted event,
    Emitter<HomeState> emit,
  ) async {
    try {
      await saveUsdRate(event.egpPerUsd);
      await _reload(
        emit,
        feedback: HomeFeedback(
          id: ++_feedbackId,
          kind: event.egpPerUsd == null
              ? HomeFeedbackKind.rateRemoved
              : HomeFeedbackKind.rateSaved,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          feedback: HomeFeedback(
            id: ++_feedbackId,
            kind: HomeFeedbackKind.rateFailed,
          ),
        ),
      );
    }
  }

  /// The currency of a row, so the payment message can format its amount.
  Currency? _currencyOf(int invoiceId) {
    for (final invoice in state.invoices) {
      if (invoice.id == invoiceId) return invoice.currency;
    }
    return null;
  }
}
