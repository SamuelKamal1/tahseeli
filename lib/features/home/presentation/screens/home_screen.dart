import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/load_failed_view.dart';
import '../../../invoice_detail/presentation/screens/invoice_detail_page.dart';
import '../../../invoice_form/presentation/screens/invoice_form_page.dart';
import '../../domain/entities/home_invoice.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_feedback.dart';
import '../bloc/home_state.dart';
import 'home_view.dart';

/// Reads the state from [HomeBloc], shows its messages and draws Home.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Opens the form and reloads Home when it closes, so an invoice saved
  /// there is in the list straight away.
  Future<void> _openInvoiceForm(BuildContext context) async {
    final bloc = context.read<HomeBloc>();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const InvoiceFormPage()));
    bloc.add(const HomeReloadRequested());
  }

  /// Opens one invoice. The detail reads the invoice itself, so Home only
  /// passes its id and reloads when the screen closes; a deletion comes back
  /// as true so the list can say the invoice is gone.
  Future<void> _openInvoice(BuildContext context, HomeInvoice invoice) async {
    final bloc = context.read<HomeBloc>();
    final deleted = await Navigator.of(context)
        .push(InvoiceDetailPage.route(invoiceId: invoice.id));
    bloc.add(const HomeReloadRequested());
    if (deleted != true || !context.mounted) return;
    AppSnackBar.show(context, message: AppStrings.of(context).invoiceDeleted);
  }

  void _showFeedback(
    BuildContext context,
    HomeFeedback? feedback,
    HomeBloc bloc,
  ) {
    if (feedback == null) return;
    final strings = AppStrings.of(context);
    switch (feedback.kind) {
      case HomeFeedbackKind.paymentRecorded:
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
              : () => bloc.add(HomePaymentUndoRequested(feedback.paymentId!)),
        );
      case HomeFeedbackKind.paymentFailed:
        AppSnackBar.show(
          context,
          message: strings.paymentFailed,
          isError: true,
        );
      case HomeFeedbackKind.rateSaved:
        AppSnackBar.show(context, message: strings.rateSaved);
      case HomeFeedbackKind.rateRemoved:
        AppSnackBar.show(context, message: strings.rateRemoved);
      case HomeFeedbackKind.rateFailed:
        AppSnackBar.show(context, message: strings.rateFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    return BlocConsumer<HomeBloc, HomeState>(
      listenWhen: (previous, current) =>
          previous.feedback?.id != current.feedback?.id,
      listener: (context, state) =>
          _showFeedback(context, state.feedback, context.read<HomeBloc>()),
      builder: (context, state) {
        if (state.status == HomeStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == HomeStatus.failed) {
          return LoadFailedView(
            onRetry: () => context.read<HomeBloc>().add(const HomeStarted()),
          );
        }
        return HomeView(
          summary: state.summary,
          invoices: state.visibleInvoices,
          filter: state.filter,
          sort: state.sort,
          attentionCount: state.attentionCount,
          today: today,
          egpPerUsd: state.egpPerUsd,
          onFilterChanged: (filter) =>
              context.read<HomeBloc>().add(HomeFilterChanged(filter)),
          onSortChanged: (sort) =>
              context.read<HomeBloc>().add(HomeSortChanged(sort)),
          onAddInvoice: () => unawaited(_openInvoiceForm(context)),
          onOpenInvoice: (invoice) => unawaited(_openInvoice(context, invoice)),
          onPaymentRecorded: (invoice, draft) => context.read<HomeBloc>().add(
            HomePaymentSubmitted(
              invoiceId: invoice.id,
              amountMinor: draft.amountMinor,
              paidOn: draft.paidOn,
            ),
          ),
          onRateChanged: (rate) =>
              context.read<HomeBloc>().add(HomeRateSubmitted(rate)),
        );
      },
    );
  }
}
