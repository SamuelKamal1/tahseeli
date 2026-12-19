import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../invoice_form/presentation/widgets/due_date_field.dart';

/// Asks for the due date of the invoice a contract is about to produce.
///
/// It opens on today, so one tap still finishes the job.
class ContractInvoiceDateSheet extends StatefulWidget {
  const ContractInvoiceDateSheet({super.key, required this.today});

  final DateTime today;

  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime today,
  }) {
    return AppSheet.show<DateTime>(
      context,
      builder: (_) => AppSheet(child: ContractInvoiceDateSheet(today: today)),
    );
  }

  @override
  State<ContractInvoiceDateSheet> createState() =>
      _ContractInvoiceDateSheetState();
}

class _ContractInvoiceDateSheetState extends State<ContractInvoiceDateSheet> {
  late DateTime _date = widget.today;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(widget.today.year - 1),
      lastDate: DateTime(widget.today.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.makeInvoiceTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 14),
        DueDateField(date: _date, onTap: _pickDate),
        const SizedBox(height: 18),
        PrimaryButton(
          label: strings.makeInvoiceConfirm,
          onPressed: () => Navigator.of(context).pop(_date),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
