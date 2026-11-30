import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// The card every bottom sheet in the app is built from.
///
/// It lifts above the keyboard so the field being typed stays visible, keeps
/// the screen padding, and scrolls when the keyboard leaves too little room.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child, this.scrollable = true});

  final Widget child;

  /// A body that scrolls by itself, such as a list, turns this off.
  final bool scrollable;

  /// Opens [builder] as a bottom sheet and returns its result.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool showDragHandle = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      showDragHandle: showDragHandle,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // The keyboard already covers the home indicator area, so the safe area
    // padding is only needed while it is closed.
    final safeBottom = keyboard > 0
        ? 0.0
        : MediaQuery.paddingOf(context).bottom;
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppDimens.screenPadding,
        0,
        AppDimens.screenPadding,
        16 + safeBottom,
      ),
      child: child,
    );
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: scrollable ? SingleChildScrollView(child: content) : content,
    );
  }
}
