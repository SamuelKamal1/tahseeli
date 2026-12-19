import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/add_icon_button.dart';

/// "العملاء" with the client count and what is still owed, plus the add button.
class ClientsHeader extends StatelessWidget {
  const ClientsHeader({
    super.key,
    required this.clientCount,
    required this.outstandingMinor,
    required this.onAddClient,
  });

  final int clientCount;
  final int outstandingMinor;
  final VoidCallback onAddClient;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final total = MoneyFormatter.label(
      outstandingMinor,
      Currency.egp,
      isArabic: strings.isArabic,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.clientsTab,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  // With no clients there is no total to show.
                  clientCount == 0
                      ? strings.clientCount(0)
                      : strings.clientsSummary(clientCount, total),
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AddIconButton(onPressed: onAddClient, tooltip: strings.addClient),
        ],
      ),
    );
  }
}
