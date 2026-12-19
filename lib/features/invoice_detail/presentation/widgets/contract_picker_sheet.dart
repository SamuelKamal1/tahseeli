import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../contracts/domain/entities/contract.dart';
import 'contract_choice_row.dart';

/// What the invoice detail should do after the picker closes.
sealed class ContractPickerResult {
  const ContractPickerResult();
}

/// The user picked a contract to link.
final class ContractPicked extends ContractPickerResult {
  const ContractPicked(this.contractId);

  final int contractId;
}

/// The user asked for a new contract instead.
final class NewContractRequested extends ContractPickerResult {
  const NewContractRequested();
}

/// Lists the contracts this invoice can still be linked to, and offers to start
/// a new one for the same client.
class ContractPickerSheet extends StatelessWidget {
  const ContractPickerSheet({super.key, required this.contracts});

  final List<Contract> contracts;

  static Future<ContractPickerResult?> show(
    BuildContext context, {
    required List<Contract> contracts,
  }) {
    return AppSheet.show<ContractPickerResult>(
      context,
      builder: (_) =>
          AppSheet(child: ContractPickerSheet(contracts: contracts)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.linkContractTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.linkContractHint,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 14),
        for (final contract in contracts) ...[
          ContractChoiceRow(
            title: contract.title,
            amountMinor: contract.amountMinor,
            currency: contract.currency,
            onTap: () => Navigator.of(context).pop(ContractPicked(contract.id)),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        ContractChoiceRow(
          title: strings.newContract,
          onTap: () => Navigator.of(context).pop(const NewContractRequested()),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
