import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/domain/usecases/record_payment.dart';
import '../../../home/domain/usecases/undo_payment.dart';
import '../../../contracts/domain/usecases/link_contract_to_invoice.dart';
import '../../domain/delete_invoice_result.dart';
import '../../domain/usecases/delete_invoice.dart';
import '../../domain/usecases/load_invoice_detail.dart';
import 'invoice_detail_event.dart';
import 'invoice_detail_feedback.dart';
import 'invoice_detail_state.dart';

/// Owns one invoice's screen: loads the invoice with its payments, records a
/// payment from it, undoes one, and reloads in place so the screen stays open.
class InvoiceDetailBloc extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  InvoiceDetailBloc({
    required this.invoiceId,
    required this.loadInvoiceDetail,
    required this.recordPayment,
    required this.undoPayment,
    required this.deleteInvoice,
    required this.linkContractToInvoice,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const InvoiceDetailState()) {
    on<InvoiceDetailStarted>((event, emit) => _load(emit));
    on<InvoiceDetailReloadRequested>((event, emit) => _reload(emit));
    on<InvoiceDetailPaymentSubmitted>(_onPaymentSubmitted);
    on<InvoiceDetailPaymentUndoRequested>(_onPaymentUndo);
    on<InvoiceDetailDeleteRequested>(_onDelete);
    on<InvoiceDetailContractLinkRequested>(_onContractLink);
  }

  /// The invoice this screen shows.
  final int invoiceId;
  final LoadInvoiceDetail loadInvoiceDetail;
  final RecordPayment recordPayment;
  final UndoPayment undoPayment;
  final DeleteInvoice deleteInvoice;
  final LinkContractToInvoice linkContractToInvoice;
  final DateTime Function() _now;
  int _feedbackId = 0;

  Future<void> _load(Emitter<InvoiceDetailState> emit) async {
    emit(state.copyWith(status: InvoiceDetailStatus.loading));
    try {
      final today = _now();
      final detail = await loadInvoiceDetail(invoiceId, today: today);
      emit(
        state.copyWith(
          status: InvoiceDetailStatus.ready,
          detail: detail,
          today: today,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: InvoiceDetailStatus.failed));
    }
  }

  /// A reload keeps the invoice on screen and swaps it when the new data
  /// arrives; only a failed read sends the screen to its error state.
  Future<void> _reload(
    Emitter<InvoiceDetailState> emit, {
    InvoiceDetailFeedback? feedback,
  }) async {
    try {
      final today = _now();
      final detail = await loadInvoiceDetail(invoiceId, today: today);
      emit(
        state.copyWith(
          status: InvoiceDetailStatus.ready,
          detail: detail,
          today: today,
          feedback: feedback,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(status: InvoiceDetailStatus.failed, feedback: feedback),
      );
    }
  }

  Future<void> _onPaymentSubmitted(
    InvoiceDetailPaymentSubmitted event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    try {
      final payment = await recordPayment(
        invoiceId: invoiceId,
        amountMinor: event.amountMinor,
        paidOn: event.paidOn,
      );
      await _reload(
        emit,
        feedback: InvoiceDetailFeedback(
          id: ++_feedbackId,
          kind: InvoiceDetailFeedbackKind.paymentRecorded,
          amountMinor: payment.amountMinor,
          currency: state.detail?.currency,
          paymentId: payment.id,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          feedback: InvoiceDetailFeedback(
            id: ++_feedbackId,
            kind: InvoiceDetailFeedbackKind.paymentFailed,
          ),
        ),
      );
    }
  }

  /// The model decides whether the invoice may go; the screen only asks.
  Future<void> _onDelete(
    InvoiceDetailDeleteRequested event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    try {
      final result = await deleteInvoice(invoiceId);
      switch (result) {
        case InvoiceDeleted():
          emit(state.copyWith(isDeleted: true));
        case InvoiceDeleteRefused():
          emit(
            state.copyWith(
              feedback: InvoiceDetailFeedback(
                id: ++_feedbackId,
                kind: InvoiceDetailFeedbackKind.deleteRefused,
              ),
            ),
          );
      }
    } catch (_) {
      emit(
        state.copyWith(
          feedback: InvoiceDetailFeedback(
            id: ++_feedbackId,
            kind: InvoiceDetailFeedbackKind.deleteFailed,
          ),
        ),
      );
    }
  }

  Future<void> _onPaymentUndo(
    InvoiceDetailPaymentUndoRequested event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    try {
      await undoPayment(event.paymentId);
      await _reload(emit);
    } catch (_) {
      emit(
        state.copyWith(
          feedback: InvoiceDetailFeedback(
            id: ++_feedbackId,
            kind: InvoiceDetailFeedbackKind.paymentFailed,
          ),
        ),
      );
    }
  }

  Future<void> _onContractLink(
    InvoiceDetailContractLinkRequested event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    try {
      await linkContractToInvoice(
        contractId: event.contractId,
        invoiceId: invoiceId,
      );
      await _reload(
        emit,
        feedback: InvoiceDetailFeedback(
          id: ++_feedbackId,
          kind: InvoiceDetailFeedbackKind.contractLinked,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          feedback: InvoiceDetailFeedback(
            id: ++_feedbackId,
            kind: InvoiceDetailFeedbackKind.contractLinkFailed,
          ),
        ),
      );
    }
  }
}
