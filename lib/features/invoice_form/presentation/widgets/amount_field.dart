import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/field_error_text.dart';
import '../../../../core/widgets/field_label.dart';
import '../../domain/currency.dart';
import 'amount_input.dart';
import 'currency_segment.dart';

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.currency,
    required this.onCurrencyChanged,
    this.showError = false,
    this.onAmountChanged,
  });

  final TextEditingController controller;
  final Currency currency;
  final ValueChanged<Currency> onCurrencyChanged;
  final bool showError;
  final ValueChanged<String>? onAmountChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.amount),
        Row(
          children: [
            Expanded(
              child: AmountInput(
                controller: controller,
                hint: strings.amountHint,
                hasError: showError,
                onChanged: onAmountChanged,
              ),
            ),
            const SizedBox(width: AppDimens.fieldGap - 4),
            CurrencySegment(value: currency, onChanged: onCurrencyChanged),
          ],
        ),
        if (showError) FieldErrorText(strings.amountRequired),
      ],
    );
  }
}
