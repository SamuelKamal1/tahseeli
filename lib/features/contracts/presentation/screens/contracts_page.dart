import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/usecases/add_client.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../../../invoice_form/domain/usecases/get_clients.dart';
import '../../domain/repositories/contract_repository.dart';
import '../../domain/usecases/load_contract_terms.dart';
import '../../domain/usecases/create_invoice_from_contract.dart';
import '../../domain/usecases/load_contracts.dart';
import '../../domain/usecases/save_contract.dart';
import '../bloc/contracts_bloc.dart';
import '../bloc/contracts_event.dart';
import 'contracts_screen.dart';

/// Contracts tab: builds the bloc from the repositories the app provides.
class ContractsPage extends StatelessWidget {
  const ContractsPage({super.key, this.isActive = true});

  /// False while another tab is showing, so the tab can reload when it comes
  /// back into view.
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContractsBloc>(
      create: (context) {
        final contracts = context.read<ContractRepository>();
        final clients = context.read<ClientRepository>();
        final invoices = context.read<InvoiceRepository>();
        return ContractsBloc(
          loadContracts: LoadContracts(contracts),
          loadTerms: LoadContractTerms(contracts),
          getClients: GetClients(clients),
          saveContract: SaveContract(contracts),
          addClient: AddClient(clients),
          createInvoiceFromContract: CreateInvoiceFromContract(
            contractRepository: contracts,
            invoiceRepository: invoices,
          ),
        )..add(const ContractsStarted());
      },
      child: ContractsScreen(isActive: isActive),
    );
  }
}
