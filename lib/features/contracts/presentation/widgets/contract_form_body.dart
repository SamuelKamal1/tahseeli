import 'package:material_ui/material_ui.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/amount_field.dart';
import '../../domain/entities/contract_term.dart';
import 'contract_client_field.dart';
import 'contract_custom_term_button.dart';
import 'contract_term_row.dart';
import 'contract_terms_hint.dart';
import 'contract_title_field.dart';

/// The scrollable fields of the new-contract form.
class ContractFormBody extends StatelessWidget {
  const ContractFormBody({
    super.key,
    required this.clientName,
    required this.onPickClient,
    required this.title,
    required this.onTitleChanged,
    required this.amountText,
    required this.currency,
    required this.onAmountChanged,
    required this.onCurrencyChanged,
    required this.terms,
    required this.selectedTermIds,
    required this.onTermToggled,
    required this.onCustomTerm,
    required this.termsHint,
  });

  final String? clientName;
  final VoidCallback onPickClient;
  final String title;
  final ValueChanged<String> onTitleChanged;
  final String amountText;
  final Currency currency;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<Currency> onCurrencyChanged;
  final List<ContractTerm> terms;
  final Set<String> selectedTermIds;
  final ValueChanged<ContractTerm> onTermToggled;
  final VoidCallback onCustomTerm;
  final String termsHint;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            spacing: AppDimens.fieldGap,
            children: [
              ContractClientField(clientName: clientName, onTap: onPickClient),
              ContractTitleField(initialText: title, onChanged: onTitleChanged),
              AmountField(
                initialText: amountText,
                currency: currency,
                onAmountChanged: onAmountChanged,
                onCurrencyChanged: onCurrencyChanged,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Column(
            spacing: 10,
            children: [
              for (final term in terms)
                ContractTermRow(
                  term: term,
                  selected: selectedTermIds.contains(term.id),
                  onTap: () => onTermToggled(term),
                ),
              ContractCustomTermButton(onPressed: onCustomTerm),
            ],
          ),
          const SizedBox(height: 10),
          ContractTermsHint(text: termsHint),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
