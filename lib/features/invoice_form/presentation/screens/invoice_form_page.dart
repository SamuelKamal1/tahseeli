import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../../domain/usecases/add_client.dart';
import '../../domain/usecases/get_clients.dart';
import '../../domain/usecases/get_invoice.dart';
import '../../domain/usecases/save_invoice.dart';
import '../bloc/invoice_form_bloc.dart';
import 'invoice_form_view.dart';

/// Entry point of the feature: wires the bloc to the repositories in context.
/// Pass [invoiceId] to edit an existing invoice.
class InvoiceFormPage extends StatelessWidget {
  const InvoiceFormPage({super.key, this.invoiceId});

  final int? invoiceId;

  @override
  Widget build(BuildContext context) {
    final clients = context.read<ClientRepository>();
    final invoices = context.read<InvoiceRepository>();
    return BlocProvider(
      create: (_) => InvoiceFormBloc(
        getClients: GetClients(clients),
        addClient: AddClient(clients),
        getInvoice: GetInvoice(invoices),
        saveInvoice: SaveInvoice(invoices),
      )..add(InvoiceFormStarted(invoiceId: invoiceId)),
      child: const InvoiceFormView(),
    );
  }
}
