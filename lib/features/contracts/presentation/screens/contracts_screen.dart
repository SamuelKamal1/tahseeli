import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/load_failed_view.dart';
import '../bloc/contracts_bloc.dart';
import '../bloc/contracts_event.dart';
import '../bloc/contracts_feedback.dart';
import '../bloc/contracts_state.dart';
import 'contract_form_page.dart';
import 'contracts_view.dart';

/// Reads the state from [ContractsBloc], shows its messages and draws the tab.
class ContractsScreen extends StatefulWidget {
  const ContractsScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends State<ContractsScreen> {
  @override
  void didUpdateWidget(ContractsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Coming back to the tab is the moment something may have changed.
    if (widget.isActive && !oldWidget.isActive) {
      context.read<ContractsBloc>().add(const ContractsReloadRequested());
    }
  }

  void _openForm() {
    Navigator.of(context)
        .push(ContractFormPage.route(context.read<ContractsBloc>()));
  }

  void _showFeedback(BuildContext context, ContractsFeedback? feedback) {
    if (feedback == null) return;
    final strings = AppStrings.of(context);
    switch (feedback.kind) {
      case ContractsFeedbackKind.created:
        AppSnackBar.show(context, message: strings.contractSaved);
      case ContractsFeedbackKind.createFailed:
        AppSnackBar.show(
          context,
          message: strings.saveContractFailed,
          isError: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContractsBloc, ContractsState>(
      listenWhen: (previous, current) =>
          previous.feedback?.id != current.feedback?.id,
      listener: (context, state) => _showFeedback(context, state.feedback),
      builder: (context, state) {
        if (state.status == ContractsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == ContractsStatus.failed) {
          return LoadFailedView(
            onRetry: () =>
                context.read<ContractsBloc>().add(const ContractsStarted()),
          );
        }
        return ContractsView(
          contracts: state.contracts,
          onNewContract: _openForm,
        );
      },
    );
  }
}
