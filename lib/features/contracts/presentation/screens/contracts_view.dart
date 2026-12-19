import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/contract.dart';
import '../widgets/contract_row.dart';
import '../widgets/contracts_empty_view.dart';
import '../widgets/contracts_header.dart';

/// Draws the contracts tab: the header and the list of contracts.
class ContractsView extends StatelessWidget {
  const ContractsView({
    super.key,
    required this.contracts,
    required this.onNewContract,
    required this.onMakeInvoice,
  });

  final List<Contract> contracts;
  final VoidCallback onNewContract;
  final ValueChanged<Contract> onMakeInvoice;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ContractsHeader(
              contractCount: contracts.length,
              onNewContract: onNewContract,
            ),
            Expanded(
              child: contracts.isEmpty
                  ? const ContractsEmptyView()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.screenPadding,
                        0,
                        AppDimens.screenPadding,
                        24,
                      ),
                      itemCount: contracts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => ContractRow(
                        contract: contracts[index],
                        onMakeInvoice: () => onMakeInvoice(contracts[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
