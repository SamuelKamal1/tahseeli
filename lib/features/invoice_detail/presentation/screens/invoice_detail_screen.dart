import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/load_failed_view.dart';
import '../../../home/presentation/widgets/record_payment_sheet.dart';
import '../../../invoice_form/presentation/screens/invoice_form_page.dart';
import '../../../contracts/domain/usecases/load_linkable_contracts.dart';
import '../../../contracts/domain/entities/contract_seed.dart';
import '../../../invoice_form/domain/entities/client.dart';
import '../../../contracts/presentation/screens/contract_form_page.dart';
import '../../../reminder/domain/entities/reminder_draft.dart';
import '../../../reminder/presentation/screens/reminder_page.dart';
import '../../domain/entities/invoice_detail.dart';
import '../bloc/invoice_detail_bloc.dart';
import '../bloc/invoice_detail_event.dart';
import '../bloc/invoice_detail_feedback.dart';
import '../bloc/invoice_detail_state.dart';
import '../widgets/contract_picker_sheet.dart';
import '../widgets/delete_invoice_sheet.dart';
import '../widgets/delete_refused_sheet.dart';
import '../widgets/invoice_detail_shell.dart';
import 'invoice_detail_view.dart';

/// Reads the state from [InvoiceDetailBloc], shows its messages and draws the
/// invoice.
class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({super.key, required this.loadLinkableContracts});

  /// Reads the contracts this invoice can be linked to.
  final LoadLinkableContracts loadLinkableContracts;

  /// Links this invoice to a contract of the same client, or starts a new
  /// contract for that client and links it straight away.
  Future<void> _linkContract(BuildContext context, InvoiceDetail detail) async {
    final bloc = context.read<InvoiceDetailBloc>();
    final candidates = await loadLinkableContracts(detail.clientId);
    if (!context.mounted) return;
    final choice = await ContractPickerSheet.show(
      context,
      contracts: candidates,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case ContractPicked(:final contractId):
        bloc.add(InvoiceDetailContractLinkRequested(contractId));
      case NewContractRequested():
        final newId = await Navigator.of(context).push(
          ContractFormPage.routeFromContext(
            context,
            seed: ContractSeed(
              client: Client(
                id: detail.clientId,
                name: detail.clientName,
                whatsapp: detail.clientWhatsapp,
              ),
              title: detail.description.trim().isEmpty
                  ? AppStrings.of(context).invoiceNumber(detail.id)
                  : detail.description,
              amountMinor: detail.amountMinor,
              currency: detail.currency,
            ),
          ),
        );
        if (newId == null || !context.mounted) return;
        bloc.add(InvoiceDetailContractLinkRequested(newId));
    }
  }

  /// Opens the form on this invoice and reloads when it closes, so an edit is
  /// on screen straight away.
  Future<void> _openForm(BuildContext context) async {
    final bloc = context.read<InvoiceDetailBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InvoiceFormPage(invoiceId: bloc.invoiceId),
      ),
    );
    if (!context.mounted) return;
    bloc.add(const InvoiceDetailReloadRequested());
  }

  /// Opens the payment sheet and records what the user confirmed. The screen
  /// stays open on the invoice it just changed.
  Future<void> _recordPayment(
    BuildContext context,
    InvoiceDetail detail,
    DateTime today,
  ) async {
    final bloc = context.read<InvoiceDetailBloc>();
    final draft = await RecordPaymentSheet.show(
      context,
      clientName: detail.clientName,
      amountMinor: detail.amountMinor,
      currency: detail.currency,
      remainingMinor: detail.remainingMinor,
      today: today,
    );
    if (draft == null) return;
    bloc.add(
      InvoiceDetailPaymentSubmitted(
        amountMinor: draft.amountMinor,
        paidOn: draft.paidOn,
      ),
    );
  }

  /// Deletes the invoice once the user confirms. An invoice that holds
  /// payments never reaches the question: the screen says why it stays.
  Future<void> _delete(BuildContext context, InvoiceDetail detail) async {
    final bloc = context.read<InvoiceDetailBloc>();
    if (detail.payments.isNotEmpty) {
      await DeleteRefusedSheet.show(context);
      return;
    }
    final confirmed = await DeleteInvoiceSheet.show(context, detail);
    if (confirmed != true || !context.mounted) return;
    bloc.add(const InvoiceDetailDeleteRequested());
  }

  /// A reminder needs somewhere to go: the client's number.
  bool _hasWhatsapp(InvoiceDetail detail) =>
      (detail.clientWhatsapp ?? '').trim().isNotEmpty;

  /// Opens the reminder for this invoice, written from its own facts.
  void _openReminder(BuildContext context, InvoiceDetail detail) {
    unawaited(
      Navigator.of(context).push(
        ReminderPage.route(
          whatsapp: detail.clientWhatsapp,
          draft: ReminderDraft(
            clientName: detail.clientName,
            description: detail.description,
            amountMinor: detail.amountMinor,
            paidMinor: detail.paidMinor,
            currency: detail.currency,
            dueDate: detail.dueDate,
          ),
        ),
      ),
    );
  }

  void _showFeedback(BuildContext context, InvoiceDetailFeedback? feedback) {
    if (feedback == null) return;
    final strings = AppStrings.of(context);
    switch (feedback.kind) {
      case InvoiceDetailFeedbackKind.paymentRecorded:
        final amount = feedback.amountMinor;
        final currency = feedback.currency;
        AppSnackBar.show(
          context,
          message: amount == null || currency == null
              ? strings.paymentRecorded('')
              : strings.paymentRecorded(
                  MoneyFormatter.label(
                    amount,
                    currency,
                    isArabic: strings.isArabic,
                  ),
                ),
          actionLabel: feedback.paymentId == null ? null : strings.undo,
          onAction: feedback.paymentId == null
              ? null
              : () => context.read<InvoiceDetailBloc>().add(
                  InvoiceDetailPaymentUndoRequested(feedback.paymentId!),
                ),
        );
      case InvoiceDetailFeedbackKind.paymentFailed:
        AppSnackBar.show(
          context,
          message: strings.paymentFailed,
          isError: true,
        );
      case InvoiceDetailFeedbackKind.deleteRefused:
        AppSnackBar.show(
          context,
          message: strings.deleteRefusedShort,
          isError: true,
        );
      case InvoiceDetailFeedbackKind.contractLinked:
        AppSnackBar.show(context, message: strings.contractLinked);
      case InvoiceDetailFeedbackKind.contractLinkFailed:
        AppSnackBar.show(
          context,
          message: strings.contractLinkFailed,
          isError: true,
        );
      case InvoiceDetailFeedbackKind.deleteFailed:
        AppSnackBar.show(context, message: strings.deleteFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
      listenWhen: (previous, current) =>
          previous.feedback?.id != current.feedback?.id ||
          previous.isDeleted != current.isDeleted,
      listener: (context, state) {
        if (state.isDeleted) {
          // Back to Home with the word that the invoice is gone.
          Navigator.of(context).pop(true);
          return;
        }
        _showFeedback(context, state.feedback);
      },
      builder: (context, state) {
        final detail = state.detail;
        final today = dateOnly(state.today ?? DateTime.now());
        if (state.status == InvoiceDetailStatus.loading) {
          return InvoiceDetailShell(
            onBack: () => Navigator.of(context).pop(),
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == InvoiceDetailStatus.failed || detail == null) {
          return InvoiceDetailShell(
            onBack: () => Navigator.of(context).pop(),
            child: LoadFailedView(
              onRetry: () => context.read<InvoiceDetailBloc>().add(
                const InvoiceDetailStarted(),
              ),
            ),
          );
        }
        return InvoiceDetailView(
          detail: detail,
          today: today,
          onBack: () => Navigator.of(context).pop(),
          onEdit: () => unawaited(_openForm(context)),
          onRecordPayment: detail.isPaid
              ? null
              : () => unawaited(_recordPayment(context, detail, today)),
          onSendReminder: detail.isPaid || !_hasWhatsapp(detail)
              ? null
              : () => _openReminder(context, detail),
          onDelete: () => unawaited(_delete(context, detail)),
          onLinkContract: detail.hasContract
              ? null
              : () => unawaited(_linkContract(context, detail)),
        );
      },
    );
  }
}
