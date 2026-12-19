import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// How many clauses are picked and where they are kept.
class ContractTermsHint extends StatelessWidget {
  const ContractTermsHint({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
    );
  }
}
