import 'package:material_ui/material_ui.dart';

import 'contract_form_screen.dart';

/// Entry point of the new-contract form.
class ContractFormPage extends StatelessWidget {
  const ContractFormPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const ContractFormPage());

  @override
  Widget build(BuildContext context) => const ContractFormScreen();
}
