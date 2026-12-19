import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/contract_status.dart';
import '../../domain/entities/contract.dart';
import 'contract_avatar.dart';
import 'contract_invoice_action.dart';
import 'contract_status_chip.dart';

/// One contract: what it is for, who it is with, its amount, where it stands,
/// and the invoice it produced.
class ContractRow extends StatelessWidget {
  const ContractRow({
    super.key,
    required this.contract,
    required this.onMakeInvoice,
    this.onTap,
  });

  final Contract contract;

  /// Opens the contract. Left empty until the contract screen exists.
  final VoidCallback? onTap;

  /// Turns this contract into its invoice.
  final VoidCallback onMakeInvoice;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final radius = BorderRadius.circular(AppDimens.cardRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ContractAvatar(status: contract.status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isolate(contract.title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isolate(contract.clientName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MoneyText(
                        minorUnits: contract.amountMinor,
                        currency: contract.currency,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ContractStatusChip(
                        label: switch (contract.status) {
                          ContractStatus.draft => strings.contractDraft,
                          ContractStatus.sent => strings.contractSent,
                          ContractStatus.signed => strings.contractSigned,
                        },
                        status: contract.status,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ContractInvoiceAction(
                contract: contract,
                onMakeInvoice: onMakeInvoice,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
