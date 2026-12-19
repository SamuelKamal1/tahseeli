import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/contract_term.dart';
import 'contract_term_checkbox.dart';

/// One clause with a checkbox. Tapping the row picks or drops the clause.
class ContractTermRow extends StatelessWidget {
  const ContractTermRow({
    super.key,
    required this.term,
    required this.selected,
    required this.onTap,
  });

  final ContractTerm term;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: AppDimens.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ContractTermCheckbox(selected: selected),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  term.textFor(isArabic: strings.isArabic),
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: AppColors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
