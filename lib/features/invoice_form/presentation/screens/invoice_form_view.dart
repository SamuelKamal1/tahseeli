import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../bloc/invoice_form_bloc.dart';
import '../widgets/invoice_form_body.dart';
import '../widgets/invoice_form_header.dart';
import '../widgets/load_failed_view.dart';

/// Add / edit invoice screen. Reads and drives [InvoiceFormBloc].
class InvoiceFormView extends StatelessWidget {
  const InvoiceFormView({super.key});

  void _onStateChanged(BuildContext context, InvoiceFormState state) {
    final strings = AppStrings.of(context);
    final bloc = context.read<InvoiceFormBloc>();
    switch (state.status) {
      case InvoiceFormStatus.saved:
        AppSnackBar.show(context, message: strings.invoiceSaved);
        // Back to the list; Home reloads when the form closes.
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          bloc.add(const InvoiceFormReset());
        }
      case InvoiceFormStatus.saveFailed:
        AppSnackBar.show(context, message: strings.saveFailed, isError: true);
      case InvoiceFormStatus.clientAddFailed:
        AppSnackBar.show(
          context,
          message: strings.addClientFailed,
          isError: true,
        );
      case InvoiceFormStatus.loading:
      case InvoiceFormStatus.ready:
      case InvoiceFormStatus.saving:
      case InvoiceFormStatus.loadFailed:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocConsumer<InvoiceFormBloc, InvoiceFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                InvoiceFormHeader(
                  title: state.isEditing
                      ? strings.editInvoice
                      : strings.newInvoice,
                  onBack: () => Navigator.maybePop(context),
                ),
                Expanded(child: _content(context, state)),
              ],
            ),
          ),
          // The action sits in the scaffold's bottom bar so the snackbar shows
          // above it instead of covering it.
          bottomNavigationBar: state.isFormVisible
              ? BottomActionBar(
                  child: PrimaryButton(
                    label: strings.saveInvoice,
                    onPressed: state.isSaving
                        ? null
                        : () => context.read<InvoiceFormBloc>().add(
                            const InvoiceFormSubmitted(),
                          ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _content(BuildContext context, InvoiceFormState state) {
    switch (state.status) {
      case InvoiceFormStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case InvoiceFormStatus.loadFailed:
        return LoadFailedView(
          onRetry: () => context.read<InvoiceFormBloc>().add(
            InvoiceFormStarted(invoiceId: state.invoiceId),
          ),
        );
      case InvoiceFormStatus.ready:
      case InvoiceFormStatus.saving:
      case InvoiceFormStatus.saved:
      case InvoiceFormStatus.saveFailed:
      case InvoiceFormStatus.clientAddFailed:
        return InvoiceFormBody(key: ValueKey(state.formVersion), state: state);
    }
  }
}
