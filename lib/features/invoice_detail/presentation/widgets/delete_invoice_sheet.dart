import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/danger_button.dart';
import '../../domain/entities/invoice_detail.dart';

/// Asks before an invoice goes, and says what will happen.
class DeleteInvoiceSheet extends StatelessWidget {
  const DeleteInvoiceSheet({super.key, required this.detail});

  final InvoiceDetail detail;

  /// True when the user confirmed the deletion.
  static Future<bool?> show(BuildContext context, InvoiceDetail detail) {
    return AppSheet.show<bool>(
      context,
      builder: (_) => DeleteInvoiceSheet(detail: detail),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final invoice = '${strings.invoice} ${isolate('#${detail.id}')}';
    final client = isolate(detail.clientName);
    return AppSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.deleteInvoiceTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            strings.deleteInvoiceBody(invoice, client),
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 20),
          DangerButton(
            label: strings.deleteConfirm,
            icon: Icons.delete_outline,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.muted,
                minimumSize: const Size(0, AppDimens.minTouch),
                textStyle: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              child: Text(strings.cancel),
            ),
          ),
        ],
      ),
    );
  }
}
