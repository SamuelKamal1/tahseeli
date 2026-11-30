import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';

/// The bar that holds a screen's main action at the bottom of the screen.
///
/// Screens pass it to [Scaffold.bottomNavigationBar], which keeps the floating
/// snackbar above the button instead of covering it.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          8,
          AppDimens.screenPadding,
          16,
        ),
        child: child,
      ),
    );
  }
}
