import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../contracts/domain/repositories/contract_repository.dart';
import '../../../contracts/domain/usecases/link_contract_to_invoice.dart';
import '../../../contracts/domain/usecases/load_linkable_contracts.dart';

import 'package:material_ui/material_ui.dart';

import '../../../home/domain/repositories/payment_repository.dart';
import '../../../home/domain/usecases/record_payment.dart';
import '../../../home/domain/usecases/undo_payment.dart';
import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../../domain/usecases/delete_invoice.dart';
import '../../domain/usecases/load_invoice_detail.dart';
import '../bloc/invoice_detail_bloc.dart';
import '../bloc/invoice_detail_event.dart';
import 'invoice_detail_screen.dart';

/// Opens one invoice and builds the bloc that reads it from the phone.
class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({super.key, required this.invoiceId, this.now});

  /// The invoice to show.
  final int invoiceId;

  /// The clock the screen reads dates from. Tests pass a fixed one.
  final DateTime Function()? now;

  /// The route answers true when the invoice was deleted, so the list behind
  /// it can say so.
  static Route<bool> route({required int invoiceId, DateTime Function()? now}) {
    return MaterialPageRoute<bool>(
      builder: (_) => InvoiceDetailPage(invoiceId: invoiceId, now: now),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InvoiceDetailBloc>(
      create: (context) => InvoiceDetailBloc(
        invoiceId: invoiceId,
        loadInvoiceDetail: LoadInvoiceDetail(
          invoiceRepository: context.read<InvoiceRepository>(),
          clientRepository: context.read<ClientRepository>(),
          paymentRepository: context.read<PaymentRepository>(),
          contractRepository: context.read<ContractRepository>(),
        ),
        recordPayment: RecordPayment(context.read<PaymentRepository>()),
        undoPayment: UndoPayment(context.read<PaymentRepository>()),
        deleteInvoice: DeleteInvoice(
          invoiceRepository: context.read<InvoiceRepository>(),
          paymentRepository: context.read<PaymentRepository>(),
        ),
        linkContractToInvoice: LinkContractToInvoice(
          context.read<ContractRepository>(),
        ),
        now: now,
      )..add(const InvoiceDetailStarted()),
      child: InvoiceDetailScreen(
        loadLinkableContracts: LoadLinkableContracts(
          context.read<ContractRepository>(),
        ),
      ),
    );
  }
}
