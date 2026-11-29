import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/field_error_text.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/money/currency.dart';
import 'amount_input.dart';
import 'currency_segment.dart';

/// Amount text plus currency. Owns the text controller, seeded from [initialText].
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.initialText,
    required this.currency,
    required this.onAmountChanged,
    required this.onCurrencyChanged,
    this.errorText,
  });

  final String initialText;
  final Currency currency;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<Currency> onCurrencyChanged;
  final String? errorText;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final errorText = widget.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.amount),
        Row(
          children: [
            Expanded(
              child: AmountInput(
                controller: _controller,
                hint: strings.amountHint,
                hasError: errorText != null,
                onChanged: widget.onAmountChanged,
              ),
            ),
            const SizedBox(width: AppDimens.fieldGap - 4),
            CurrencySegment(
              value: widget.currency,
              onChanged: widget.onCurrencyChanged,
            ),
          ],
        ),
        if (errorText != null) FieldErrorText(errorText),
      ],
    );
  }
}
