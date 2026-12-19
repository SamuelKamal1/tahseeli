import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/contracts_bloc.dart';
import 'contract_form_screen.dart';

/// Entry point of the new-contract form.
///
/// The form works on the tab's [ContractsBloc], so the route carries it: a
/// pushed route is built above the tab's provider and could not read it.
class ContractFormPage extends StatelessWidget {
  const ContractFormPage({super.key, required this.bloc});

  final ContractsBloc bloc;

  static Route<void> route(ContractsBloc bloc) =>
      MaterialPageRoute<void>(builder: (_) => ContractFormPage(bloc: bloc));

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContractsBloc>.value(
      value: bloc,
      child: const ContractFormScreen(),
    );
  }
}
