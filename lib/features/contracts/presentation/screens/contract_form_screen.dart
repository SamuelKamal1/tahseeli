import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/utils/amount_input_text.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../invoice_form/domain/entities/client.dart';
import '../../../invoice_form/presentation/widgets/add_client_sheet.dart';
import '../../../invoice_form/presentation/widgets/client_picker_result.dart';
import '../../../invoice_form/presentation/widgets/client_picker_sheet.dart';
import '../../domain/entities/contract_clause.dart';
import '../../domain/entities/contract_draft.dart';
import '../../domain/entities/contract_seed.dart';
import '../../domain/entities/contract_term.dart';
import '../bloc/contracts_bloc.dart';
import '../bloc/contracts_event.dart';
import '../bloc/contracts_feedback.dart';
import '../bloc/contracts_state.dart';
import '../widgets/contract_form_body.dart';
import '../widgets/contract_form_header.dart';

/// New contract: the client, what it is for, the amount and the clauses.
class ContractFormScreen extends StatefulWidget {
  const ContractFormScreen({super.key, this.seed});

  /// What the form opens with when it is started from an invoice.
  final ContractSeed? seed;

  @override
  State<ContractFormScreen> createState() => _ContractFormScreenState();
}

class _ContractFormScreenState extends State<ContractFormScreen> {
  Client? _client;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    if (seed == null) return;
    _client = seed.client;
    _title = seed.title;
    _amountText = AmountInputText.fromMinor(seed.amountMinor);
    _currency = seed.currency;
  }

  String _title = '';
  String _amountText = '';
  Currency _currency = Currency.egp;
  final _selectedTermIds = <String>{};

  int get _amountMinor {
    final value = double.tryParse(_amountText.replaceAll(',', ''));
    return value == null ? 0 : (value * 100).round();
  }

  bool get _canSave =>
      _client != null &&
      _title.trim().isNotEmpty &&
      _amountMinor > 0 &&
      _selectedTermIds.isNotEmpty;

  List<ContractClause> _clausesFrom(List<ContractTerm> terms) => [
    for (final term in terms)
      if (_selectedTermIds.contains(term.id))
        ContractClause(textAr: term.textAr, textEn: term.textEn),
  ];

  void _toggleTerm(ContractTerm term) {
    setState(() {
      if (!_selectedTermIds.remove(term.id)) _selectedTermIds.add(term.id);
    });
  }

  Future<void> _pickClient(List<Client> clients) async {
    final result = await ClientPickerSheet.show(
      context,
      clients: clients,
      selectedId: _client?.id,
    );
    if (!mounted) return;
    switch (result) {
      case ClientPicked(:final client):
        setState(() => _client = client);
      case AddNewClientRequested():
        final data = await AddClientSheet.show(context);
        if (data != null && mounted) {
          context.read<ContractsBloc>().add(
            ContractsClientAddSubmitted(
              name: data.name,
              whatsapp: data.whatsapp,
            ),
          );
        }
      case null:
        break;
    }
  }

  void _save(List<ContractTerm> terms) {
    final client = _client;
    if (client == null) return;
    context.read<ContractsBloc>().add(
      ContractsCreateSubmitted(
        ContractDraft(
          clientId: client.id,
          title: _title.trim(),
          amountMinor: _amountMinor,
          currency: _currency,
          clauses: _clausesFrom(terms),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocConsumer<ContractsBloc, ContractsState>(
      listenWhen: (previous, current) =>
          previous.feedback?.id != current.feedback?.id,
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback?.kind != ContractsFeedbackKind.created) return;
        // The caller gets the new id, so an invoice can be linked to it.
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(feedback?.createdId);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                ContractFormHeader(
                  title: strings.newContract,
                  subtitle: strings.contractTermsSubtitle,
                  onBack: () => Navigator.maybePop(context),
                ),
                Expanded(
                  child: ContractFormBody(
                    clientName: _client?.name,
                    onPickClient: () => _pickClient(state.clients),
                    isClientLocked: widget.seed != null,
                    title: _title,
                    onTitleChanged: (value) => _title = value,
                    amountText: _amountText,
                    currency: _currency,
                    onAmountChanged: (value) => _amountText = value,
                    onCurrencyChanged: (currency) =>
                        setState(() => _currency = currency),
                    terms: state.terms,
                    selectedTermIds: _selectedTermIds,
                    onTermToggled: _toggleTerm,
                    onCustomTerm: () {},
                    termsHint: strings.contractTermsCount(
                      _selectedTermIds.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomActionBar(
            child: PrimaryButton(
              label: strings.saveContract,
              onPressed: _canSave && !state.isSaving
                  ? () => _save(state.terms)
                  : null,
            ),
          ),
        );
      },
    );
  }
}
