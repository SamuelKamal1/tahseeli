import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../invoice_form/presentation/widgets/add_client_sheet.dart';
import '../bloc/clients_bloc.dart';
import '../bloc/clients_event.dart';
import '../bloc/clients_feedback.dart';
import '../bloc/clients_state.dart';
import '../widgets/clients_load_failed_view.dart';
import 'clients_view.dart';

/// Reads the state from [ClientsBloc], shows its messages and draws the tab.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  @override
  void didUpdateWidget(ClientsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Coming back to the tab is the moment an invoice may have been added or
    // paid elsewhere, so the dues are read again.
    if (widget.isActive && !oldWidget.isActive) {
      context.read<ClientsBloc>().add(const ClientsReloadRequested());
    }
  }

  Future<void> _addClient() async {
    final data = await AddClientSheet.show(context);
    if (data == null || !mounted) return;
    context.read<ClientsBloc>().add(ClientsAddSubmitted(data.name));
  }

  void _showFeedback(BuildContext context, ClientsFeedback? feedback) {
    if (feedback == null) return;
    final strings = AppStrings.of(context);
    switch (feedback.kind) {
      case ClientsFeedbackKind.clientAdded:
        AppSnackBar.show(context, message: strings.clientAdded);
      case ClientsFeedbackKind.addFailed:
        AppSnackBar.show(
          context,
          message: strings.addClientFailed,
          isError: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientsBloc, ClientsState>(
      listenWhen: (previous, current) =>
          previous.feedback?.id != current.feedback?.id,
      listener: (context, state) => _showFeedback(context, state.feedback),
      builder: (context, state) {
        if (state.status == ClientsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == ClientsStatus.failed) {
          return ClientsLoadFailedView(
            onRetry: () =>
                context.read<ClientsBloc>().add(const ClientsStarted()),
          );
        }
        return ClientsView(
          clients: state.visibleClients,
          totalClients: state.clientCount,
          outstandingMinor: state.outstandingEgpMinor,
          isSearching: state.isSearching,
          onQueryChanged: (query) =>
              context.read<ClientsBloc>().add(ClientsQueryChanged(query)),
          onAddClient: _addClient,
        );
      },
    );
  }
}
