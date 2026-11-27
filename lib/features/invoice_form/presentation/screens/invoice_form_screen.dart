import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/mock_clients.dart';
import '../../domain/client.dart';
import '../../domain/currency.dart';
import '../widgets/amount_field.dart';
import '../widgets/auto_reminder_tile.dart';
import '../widgets/client_picker_field.dart';
import '../widgets/client_picker_sheet.dart';
import '../widgets/description_field.dart';
import '../widgets/due_date_field.dart';
import '../widgets/invoice_form_header.dart';

/// Add invoice screen. UI phase: state is local and data is mock.
/// The logic phase moves this state into a Bloc.
class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  Client? _client;
  Currency _currency = Currency.egp;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  bool _autoReminder = true;
  bool _submitted = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _amountMissing =>
      (double.tryParse(_amountController.text) ?? 0) <= 0;

  Future<void> _pickClient() async {
    final chosen = await ClientPickerSheet.show(
      context,
      clients: mockClients,
      selectedId: _client?.id,
    );
    if (chosen != null) setState(() => _client = chosen);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    setState(() => _submitted = true);
    if (_client == null || _amountMissing) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.of(context).invoiceSavedPreview)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            InvoiceFormHeader(onBack: () => Navigator.maybePop(context)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.screenPadding,
                  vertical: 4,
                ),
                child: Column(
                  spacing: AppDimens.fieldGap,
                  children: [
                    ClientPickerField(
                      selected: _client,
                      onTap: _pickClient,
                      showError: _submitted && _client == null,
                    ),
                    AmountField(
                      controller: _amountController,
                      currency: _currency,
                      onCurrencyChanged: (c) => setState(() => _currency = c),
                      showError: _submitted && _amountMissing,
                      onAmountChanged: (_) => setState(() {}),
                    ),
                    DescriptionField(controller: _descriptionController),
                    DueDateField(date: _dueDate, onTap: _pickDate),
                    AutoReminderTile(
                      value: _autoReminder,
                      onChanged: (v) => setState(() => _autoReminder = v),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding, 8, AppDimens.screenPadding, 16),
              child: PrimaryButton(
                label: AppStrings.of(context).saveInvoice,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
