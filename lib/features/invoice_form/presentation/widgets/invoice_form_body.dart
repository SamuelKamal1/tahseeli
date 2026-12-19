import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/amount_field.dart';
import '../bloc/invoice_form_bloc.dart';
import '../utils/invoice_form_error_messages.dart';
import 'add_client_sheet.dart';
import 'auto_reminder_tile.dart';
import 'client_picker_field.dart';
import 'client_picker_result.dart';
import 'client_picker_sheet.dart';
import 'description_field.dart';
import 'due_date_field.dart';

/// The scrollable fields of the invoice form. Sends user input to the bloc.
class InvoiceFormBody extends StatelessWidget {
  const InvoiceFormBody({super.key, required this.state});

  final InvoiceFormState state;

  Future<void> _pickClient(BuildContext context) async {
    final bloc = context.read<InvoiceFormBloc>();
    final result = await ClientPickerSheet.show(
      context,
      clients: state.clients,
      selectedId: state.selectedClient?.id,
    );
    if (!context.mounted) return;
    switch (result) {
      case ClientPicked(:final client):
        bloc.add(InvoiceFormClientSelected(client));
      case AddNewClientRequested():
        final data = await AddClientSheet.show(context);
        if (data != null) {
          bloc.add(
            InvoiceFormClientAdded(name: data.name, whatsapp: data.whatsapp),
          );
        }
      case null:
        break;
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final bloc = context.read<InvoiceFormBloc>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) bloc.add(InvoiceFormDueDateChanged(picked));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final bloc = context.read<InvoiceFormBloc>();
    final errors = state.visibleErrors;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: 4,
      ),
      child: Column(
        spacing: AppDimens.fieldGap,
        children: [
          ClientPickerField(
            selected: state.selectedClient,
            onTap: () => _pickClient(context),
            errorText: InvoiceFormErrorMessages.client(strings, errors.client),
          ),
          AmountField(
            initialText: state.amountText,
            currency: state.currency,
            errorText: InvoiceFormErrorMessages.amount(strings, errors.amount),
            onAmountChanged: (text) => bloc.add(InvoiceFormAmountChanged(text)),
            onCurrencyChanged: (c) => bloc.add(InvoiceFormCurrencyChanged(c)),
          ),
          DescriptionField(
            initialText: state.description,
            onChanged: (text) => bloc.add(InvoiceFormDescriptionChanged(text)),
          ),
          DueDateField(date: state.dueDate, onTap: () => _pickDate(context)),
          AutoReminderTile(
            value: state.autoReminder,
            onChanged: (v) =>
                bloc.add(InvoiceFormAutoReminderChanged(enabled: v)),
          ),
        ],
      ),
    );
  }
}
