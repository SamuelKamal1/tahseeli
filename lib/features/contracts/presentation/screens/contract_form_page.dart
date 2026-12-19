import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../../../invoice_form/domain/usecases/add_client.dart';
import '../../../invoice_form/domain/usecases/get_clients.dart';
import '../../domain/entities/contract_seed.dart';
import '../../domain/repositories/contract_repository.dart';
import '../../domain/usecases/create_invoice_from_contract.dart';
import '../../domain/usecases/load_contract_terms.dart';
import '../../domain/usecases/load_contracts.dart';
import '../../domain/usecases/save_contract.dart';
import '../bloc/contracts_bloc.dart';
import '../bloc/contracts_event.dart';
import 'contract_form_screen.dart';

/// Entry point of the new-contract form.
///
/// The form works on a [ContractsBloc], so the route carries it: a pushed route
/// is built above the tab's provider and could not read it.
class ContractFormPage extends StatelessWidget {
  const ContractFormPage({super.key, required this.bloc, this.seed});

  final ContractsBloc bloc;

  /// What the form opens with, when the caller already knows it.
  final ContractSeed? seed;

  static Route<int?> route(ContractsBloc bloc) =>
      MaterialPageRoute<int?>(builder: (_) => ContractFormPage(bloc: bloc));

  /// Opens the form from a screen that has no contracts bloc of its own, such
  /// as the invoice detail, and builds one from the repositories in context.
  static Route<int?> routeFromContext(
    BuildContext context, {
    ContractSeed? seed,
  }) {
    final contracts = context.read<ContractRepository>();
    final clients = context.read<ClientRepository>();
    final invoices = context.read<InvoiceRepository>();
    return MaterialPageRoute<int?>(
      builder: (_) => ContractFormPage(
        seed: seed,
        bloc: ContractsBloc(
          loadContracts: LoadContracts(contracts),
          loadTerms: LoadContractTerms(contracts),
          getClients: GetClients(clients),
          saveContract: SaveContract(contracts),
          addClient: AddClient(clients),
          createInvoiceFromContract: CreateInvoiceFromContract(
            contractRepository: contracts,
            invoiceRepository: invoices,
          ),
        )..add(const ContractsStarted()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContractsBloc>.value(
      value: bloc,
      child: ContractFormScreen(seed: seed),
    );
  }
}
