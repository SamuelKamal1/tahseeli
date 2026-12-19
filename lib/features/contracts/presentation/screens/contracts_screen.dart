import 'package:material_ui/material_ui.dart';

import '../../domain/entities/contract_summary.dart';
import 'contract_form_page.dart';
import 'contracts_view.dart';

/// Shows the contracts and opens the form for a new one.
class ContractsScreen extends StatelessWidget {
  const ContractsScreen({super.key, required this.contracts});

  final List<ContractSummary> contracts;

  @override
  Widget build(BuildContext context) {
    return ContractsView(
      contracts: contracts,
      onNewContract: () => Navigator.of(context).push(ContractFormPage.route()),
    );
  }
}
