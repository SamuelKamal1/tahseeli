import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/invoice_sort.dart';
import 'invoice_sort_row.dart';

/// Bottom sheet that picks how the invoice list is ordered.
class InvoiceSortSheet extends StatelessWidget {
  const InvoiceSortSheet({super.key, required this.selected});

  final InvoiceSort selected;

  static Future<InvoiceSort?> show(
    BuildContext context, {
    required InvoiceSort selected,
  }) {
    return showModalBottomSheet<InvoiceSort>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => InvoiceSortSheet(selected: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          16,
          AppDimens.screenPadding,
          12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.sortTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final sort in InvoiceSort.values)
              InvoiceSortRow(
                label: _label(strings, sort),
                selected: sort == selected,
                onTap: () => Navigator.of(context).pop(sort),
              ),
          ],
        ),
      ),
    );
  }

  String _label(AppStrings strings, InvoiceSort sort) => switch (sort) {
    InvoiceSort.urgency => strings.sortByUrgency,
    InvoiceSort.amount => strings.sortByAmount,
    InvoiceSort.clientName => strings.sortByClientName,
  };
}
