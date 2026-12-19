import 'package:material_ui/material_ui.dart';

import '../demo/demo_contracts.dart';
import 'contracts_screen.dart';

/// Contracts tab. Shows sample contracts until the contracts logic lands.
class ContractsPage extends StatelessWidget {
  const ContractsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ContractsScreen(contracts: DemoContracts.contracts);
}
