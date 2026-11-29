import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_preview_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Debug-only top bar button that flips AR/EN while reviewing screens.
///
/// Renders nothing in release builds, or when no [LanguagePreviewScope] is
/// above it. It belongs in the top bar so it never floats over content.
class LanguagePreviewToggle extends StatelessWidget {
  const LanguagePreviewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    final scope = LanguagePreviewScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();

    final isArabic = scope.locale.languageCode == 'ar';
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(
          color: AppColors.border,
          width: AppDimens.borderWidth,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => scope.onLocaleChanged(Locale(isArabic ? 'en' : 'ar')),
        child: SizedBox(
          height: AppDimens.iconButtonSize,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                isArabic ? 'EN' : 'عربي',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
