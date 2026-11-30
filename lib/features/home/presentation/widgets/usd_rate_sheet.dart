import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/form_box.dart';
import '../../../../core/widgets/primary_button.dart';
import 'usd_rate_choice.dart';

/// Bottom sheet where the user types the EGP price of one USD. The rate is
/// theirs, entered once; the USD card uses it for the approximate line.
class UsdRateSheet extends StatefulWidget {
  const UsdRateSheet({super.key, this.currentRate});

  final double? currentRate;

  /// Returns the chosen rate, [UsdRateChoice.cleared], or null when dismissed.
  static Future<UsdRateChoice?> show(
    BuildContext context, {
    double? currentRate,
  }) {
    return AppSheet.show<UsdRateChoice>(
      context,
      builder: (_) => UsdRateSheet(currentRate: currentRate),
    );
  }

  @override
  State<UsdRateSheet> createState() => _UsdRateSheetState();
}

class _UsdRateSheetState extends State<UsdRateSheet> {
  late final TextEditingController _rate = TextEditingController(
    text: widget.currentRate == null ? '' : '${widget.currentRate}',
  );
  String? _error;

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    final value = double.tryParse(_rate.text.trim());
    if (value == null || value <= 0) {
      setState(() => _error = AppStrings.of(context).usdRateInvalid);
      return;
    }
    Navigator.of(context).pop(UsdRateChoice(value));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.usdRateTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            strings.usdRateHint,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 16),
          FieldLabel(strings.usdRateField),
          FormBox(
            height: AppDimens.fieldHeight,
            hasError: _error != null,
            child: TextField(
              controller: _rate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: '48.5',
                hintStyle: TextStyle(color: AppColors.muted),
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.destructive,
              ),
            ),
          ],
          const SizedBox(height: 20),
          PrimaryButton(label: strings.save, onPressed: _save),
          if (widget.currentRate != null) ...[
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(UsdRateChoice.cleared),
                child: Text(
                  strings.removeRate,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
