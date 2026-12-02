import 'package:material_ui/material_ui.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/client_summary.dart';

/// What the client still owes: amber normally, red when something is overdue
/// and a muted zero when nothing is open.
///
/// A client who owes in both currencies shows the pounds on one line and the
/// dollars on the next, at the same size, because neither debt is less real and
/// the two are never added together.
class ClientAmount extends StatelessWidget {
  const ClientAmount({super.key, required this.client});

  final ClientSummary client;

  @override
  Widget build(BuildContext context) {
    if (!client.hasOutstanding) {
      return const Text(
        '0',
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
        ),
      );
    }
    final color = client.hasOverdue ? AppColors.destructive : AppColors.amber;
    final amounts = <Widget>[
      if (client.hasEgpOutstanding)
        MoneyText(
          minorUnits: client.outstandingEgpMinor,
          currency: Currency.egp,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      if (client.hasUsdOutstanding)
        MoneyText(
          minorUnits: client.outstandingUsdMinor,
          currency: Currency.usd,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
    ];
    if (amounts.length == 1) return amounts.single;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [amounts.first, const SizedBox(height: 2), amounts.last],
    );
  }
}
