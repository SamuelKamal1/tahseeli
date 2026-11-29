import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/home_filter.dart';
import 'invoice_filter_chip.dart';

/// The All / Due soon / Overdue / Paid row.
class InvoiceFilterChips extends StatelessWidget {
  const InvoiceFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final HomeFilter selected;
  final ValueChanged<HomeFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final filters = HomeFilter.values;
    return Row(
      children: [
        for (var index = 0; index < filters.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: InvoiceFilterChip(
              label: _label(strings, filters[index]),
              selected: filters[index] == selected,
              onTap: () => onChanged(filters[index]),
            ),
          ),
        ],
      ],
    );
  }

  String _label(AppStrings strings, HomeFilter filter) => switch (filter) {
    HomeFilter.all => strings.filterAll,
    HomeFilter.dueSoon => strings.filterDueSoon,
    HomeFilter.overdue => strings.filterOverdue,
    HomeFilter.paid => strings.filterPaid,
  };
}
