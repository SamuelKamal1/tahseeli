import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/contract_term.dart';
import '../demo/demo_contracts.dart';
import '../widgets/contract_form_body.dart';
import '../widgets/contract_form_header.dart';

/// New contract: the client, what it is for, the amount and the clauses.
/// Holds the picked clauses and the currency while the screen is open.
class ContractFormScreen extends StatefulWidget {
  const ContractFormScreen({super.key});

  @override
  State<ContractFormScreen> createState() => _ContractFormScreenState();
}

class _ContractFormScreenState extends State<ContractFormScreen> {
  final _selectedTermIds = <String>{};
  Currency _currency = Currency.egp;

  void _toggleTerm(ContractTerm term) {
    setState(() {
      if (!_selectedTermIds.remove(term.id)) _selectedTermIds.add(term.id);
    });
  }

  void _preview() {
    final strings = AppStrings.of(context);
    AppSnackBar.show(context, message: strings.contractPreviewSoon);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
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
                clientName: DemoContracts.clientName,
                onPickClient: () {},
                title: '',
                onTitleChanged: (_) {},
                amountText: '',
                currency: _currency,
                onAmountChanged: (_) {},
                onCurrencyChanged: (currency) =>
                    setState(() => _currency = currency),
                terms: DemoContracts.terms,
                selectedTermIds: _selectedTermIds,
                onTermToggled: _toggleTerm,
                onCustomTerm: () {},
                termsHint: strings.contractTermsCount(_selectedTermIds.length),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: strings.previewContract,
          onPressed: _preview,
        ),
      ),
    );
  }
}
