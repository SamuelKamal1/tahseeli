import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/amount_parser.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/form_box.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/money/currency.dart';
import '../../domain/entities/payment_draft.dart';

/// Bottom sheet that records one payment against an invoice. It allows a part
/// of the amount, so a client paying in instalments is covered.
class RecordPaymentSheet extends StatefulWidget {
  const RecordPaymentSheet({
    super.key,
    required this.clientName,
    required this.amountMinor,
    required this.currency,
    required this.remainingMinor,
    required this.today,
  });

  final String clientName;
  final int amountMinor;
  final Currency currency;

  /// What the client still owes, which caps the amount.
  final int remainingMinor;
  final DateTime today;

  /// Returns what the user confirmed, or null when dismissed.
  static Future<PaymentDraft?> show(
    BuildContext context, {
    required String clientName,
    required int amountMinor,
    required Currency currency,
    required int remainingMinor,
    required DateTime today,
  }) {
    return AppSheet.show<PaymentDraft>(
      context,
      builder: (_) => RecordPaymentSheet(
        clientName: clientName,
        amountMinor: amountMinor,
        currency: currency,
        remainingMinor: remainingMinor,
        today: today,
      ),
    );
  }

  @override
  State<RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<RecordPaymentSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: AmountParser.format(widget.remainingMinor),
  );
  late DateTime _date = widget.today;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = AmountParser.toMinor(_amount.text);
    final strings = AppStrings.of(context);
    if (parsed == null || parsed <= 0) {
      setState(() => _error = strings.amountInvalid);
      return;
    }
    if (parsed > widget.remainingMinor) {
      setState(() => _error = strings.paymentTooLarge);
      return;
    }
    Navigator.of(context)
        .pop(PaymentDraft(amountMinor: parsed, paidOn: dateOnly(_date)));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final language = strings.locale.languageCode;
    final total = MoneyFormatter.label(
      widget.amountMinor,
      widget.currency,
      isArabic: strings.isArabic,
    );
    final remaining = MoneyFormatter.label(
      widget.remainingMinor,
      widget.currency,
      isArabic: strings.isArabic,
    );
    final dateLabel = dateOnly(_date) == dateOnly(widget.today)
        ? strings.paymentToday
        : AppDateFormatter.short(_date, language);
    return AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.recordPayment,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.clientName} · $total',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          FieldLabel(strings.paymentAmount),
          FormBox(
            height: AppDimens.fieldHeight,
            hasError: _error != null,
            child: TextField(
              controller: _amount,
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
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _error ?? strings.paymentRemaining(remaining),
            style: TextStyle(
              fontSize: 12.5,
              color: _error == null ? AppColors.muted : AppColors.destructive,
            ),
          ),
          const SizedBox(height: 14),
          FieldLabel(strings.paymentDate),
          FormBox(
            height: AppDimens.fieldHeight,
            onTap: _pickDate,
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dateLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: strings.confirmPayment, onPressed: _submit),
        ],
      ),
    );
  }
}
