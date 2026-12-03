import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/back_icon_button.dart';
import '../../../home/domain/entities/invoice_status.dart';
import '../../../home/presentation/widgets/invoice_status_badge.dart';
import 'edit_icon_button.dart';

/// Back button, the invoice number and the status pill, as in the design.
class InvoiceDetailHeader extends StatelessWidget {
  const InvoiceDetailHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.status,
    required this.statusLabel,
    required this.onBack,
    this.onEdit,
  });

  final String title;

  /// The invoice number, under the name. Left out when the title is already
  /// the number.
  final String? subtitle;
  final InvoiceStatus status;
  final String statusLabel;
  final VoidCallback onBack;

  /// Opens the form on this invoice. Null hides the edit button.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        12,
      ),
      child: Row(
        children: [
          BackIconButton(onPressed: onBack, tooltip: strings.back),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                if (subtitle case final subtitle?) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          InvoiceStatusBadge(label: statusLabel, status: status),
          if (onEdit case final onEdit?) ...[
            const SizedBox(width: 8),
            EditIconButton(onPressed: onEdit, tooltip: strings.editInvoice),
          ],
        ],
      ),
    );
  }
}
