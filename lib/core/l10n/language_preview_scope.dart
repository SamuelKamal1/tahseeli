import 'package:material_ui/material_ui.dart';

/// Holds the preview locale and its setter for the debug language toggle.
///
/// It sits above the navigator, so every screen can show
/// [LanguagePreviewToggle] in its top bar. Screens pumped on their own (in a
/// test, or in a release build) have no scope and show no toggle.
class LanguagePreviewScope extends InheritedWidget {
  const LanguagePreviewScope({
    super.key,
    required this.locale,
    required this.onLocaleChanged,
    required super.child,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  static LanguagePreviewScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguagePreviewScope>();

  @override
  bool updateShouldNotify(LanguagePreviewScope oldWidget) =>
      locale != oldWidget.locale;
}
