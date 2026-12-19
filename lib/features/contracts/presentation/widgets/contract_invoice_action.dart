import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../domain/entities/contract.dart';

/// Under a contract row: the invoice it produced, or the action that makes one.
class ContractInvoiceAction extends StatelessWidget {
  const ContractInvoiceAction({
    super.key,
    required this.contract,
    required this.onMakeInvoice,
  });

  final Contract contract;
  final VoidCallback onMakeInvoice;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final invoiceId = contract.invoiceId;
    final invoiceTitle = contract.invoiceTitle ?? contract.title;
    if (invoiceId != null) {
      return Row(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 15,
            color: AppColors.greenText,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              strings.contractInvoice(invoiceId, isolate(invoiceTitle)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.greenText,
              ),
            ),
          ),
        ],
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onMakeInvoice,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, size: 15, color: AppColors.primary),
              const SizedBox(width: 2),
              Text(
                strings.makeInvoiceFromContract,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
