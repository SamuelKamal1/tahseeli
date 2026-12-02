import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// How much of the invoice is paid, drawn as a thin bar filling from the start
/// of the reading direction.
class PaymentProgressBar extends StatelessWidget {
  const PaymentProgressBar({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final fraction = percent.clamp(0, 100) / 100;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: double.infinity,
        height: 8,
        color: AppColors.background,
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: fraction,
          heightFactor: 1,
          child: const ColoredBox(color: AppColors.primary),
        ),
      ),
    );
  }
}
