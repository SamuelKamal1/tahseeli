import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// The quiet red action at the end of the invoice, away from the actions the
/// user reaches for every day.
class DeleteInvoiceButton extends StatelessWidget {
  const DeleteInvoiceButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.delete_outline, size: 20),
        label: Text(strings.deleteInvoice),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.destructive,
          minimumSize: const Size(0, 48),
          textStyle: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
