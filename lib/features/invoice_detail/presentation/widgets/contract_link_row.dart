import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/invoice_detail.dart';

/// On the invoice detail: the contract behind this invoice, or the action that
/// links one.
class ContractLinkRow extends StatelessWidget {
  const ContractLinkRow({
    super.key,
    required this.detail,
    required this.onLink,
  });

  final InvoiceDetail detail;
  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final title = detail.contractTitle;
    final isLinked = title != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.description_outlined,
            size: 18,
            color: AppColors.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title ?? strings.noContractLinked,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isLinked ? FontWeight.w600 : FontWeight.w400,
                color: isLinked ? AppColors.foreground : AppColors.muted,
              ),
            ),
          ),
          if (!isLinked) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onLink,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                minimumSize: const Size(0, AppDimens.minTouch),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(strings.linkContract),
            ),
          ],
        ],
      ),
    );
  }
}
