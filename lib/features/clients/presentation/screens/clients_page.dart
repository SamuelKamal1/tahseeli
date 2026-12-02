import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../home/domain/repositories/payment_repository.dart';
import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../../../invoice_form/domain/usecases/add_client.dart';
import '../../domain/usecases/load_clients.dart';
import '../bloc/clients_bloc.dart';
import '../bloc/clients_event.dart';
import 'clients_screen.dart';

/// Clients tab: builds the bloc from the repositories the app provides.
class ClientsPage extends StatelessWidget {
  const ClientsPage({super.key, this.isActive = true});

  /// False while another tab is showing, so the tab can reload its dues when it
  /// comes back into view.
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ClientsBloc>(
      create: (context) => ClientsBloc(
        loadClients: LoadClients(
          clientRepository: context.read<ClientRepository>(),
          invoiceRepository: context.read<InvoiceRepository>(),
          paymentRepository: context.read<PaymentRepository>(),
        ),
        addClient: AddClient(context.read<ClientRepository>()),
      )..add(const ClientsStarted()),
      child: ClientsScreen(isActive: isActive),
    );
  }
}
