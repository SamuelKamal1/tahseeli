import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/client_summary.dart';

/// What the client still owes: amber normally, red when something is overdue
/// and a muted zero when nothing is open.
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
    return MoneyText(
      minorUnits: client.outstandingMinor,
      currency: client.currency,
      style: TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        color: client.hasOverdue ? AppColors.destructive : AppColors.amber,
      ),
    );
  }
}
