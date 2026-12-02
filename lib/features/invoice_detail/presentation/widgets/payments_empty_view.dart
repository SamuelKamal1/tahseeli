import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// Shown inside the payments card while nothing has been paid yet.
class PaymentsEmptyView extends StatelessWidget {
  const PaymentsEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Text(
          strings.noPaymentsYet,
          style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
        ),
      ),
    );
  }
}
