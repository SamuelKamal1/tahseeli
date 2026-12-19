import 'package:material_ui/material_ui.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../../../core/widgets/money_text.dart';

/// One row in the contract picker: a contract's title and amount, or the
/// new-contract row when no amount is given.
class ContractChoiceRow extends StatelessWidget {
  const ContractChoiceRow({
    super.key,
    required this.title,
    required this.onTap,
    this.amountMinor,
    this.currency,
  });

  final String title;
  final VoidCallback onTap;
  final int? amountMinor;
  final Currency? currency;

  @override
  Widget build(BuildContext context) {
    final minor = amountMinor;
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: minor == null ? AppColors.primary : AppColors.border,
          width: AppDimens.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isolate(title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: minor == null
                        ? AppColors.primary
                        : AppColors.foreground,
                  ),
                ),
              ),
              if (minor != null && currency != null) ...[
                const SizedBox(width: 10),
                MoneyText(
                  minorUnits: minor,
                  currency: currency!,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
