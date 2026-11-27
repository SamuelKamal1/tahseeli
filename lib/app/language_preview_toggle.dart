import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Debug-only chip to flip AR/EN while reviewing screens. Not shipped in release.
class LanguagePreviewToggle extends StatelessWidget {
  const LanguagePreviewToggle({
    super.key,
    required this.locale,
    required this.onChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    final isArabic = locale.languageCode == 'ar';
    return Material(
      color: AppColors.foreground,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => onChanged(Locale(isArabic ? 'en' : 'ar')),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            isArabic ? 'EN' : 'عربي',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
