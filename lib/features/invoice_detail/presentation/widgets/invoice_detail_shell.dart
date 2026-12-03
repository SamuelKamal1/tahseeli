import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/back_icon_button.dart';

/// The screen while the invoice is loading or could not be read: the back
/// button, so the user can leave, and whatever fills the space under it.
class InvoiceDetailShell extends StatelessWidget {
  const InvoiceDetailShell({
    super.key,
    required this.onBack,
    required this.child,
  });

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                8,
                AppDimens.screenPadding,
                12,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: BackIconButton(onPressed: onBack, tooltip: strings.back),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
