import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/money/currency.dart';
import 'currency_segment_option.dart';

class CurrencySegment extends StatelessWidget {
  const CurrencySegment({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Currency value;
  final ValueChanged<Currency> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Container(
      width: 130,
      height: AppDimens.fieldHeight,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: CurrencySegmentOption(
              label: strings.currencyEgp,
              selected: value == Currency.egp,
              onTap: () => onChanged(Currency.egp),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: CurrencySegmentOption(
              label: strings.currencyUsd,
              selected: value == Currency.usd,
              onTap: () => onChanged(Currency.usd),
            ),
          ),
        ],
      ),
    );
  }
}
