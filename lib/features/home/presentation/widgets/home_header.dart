import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/language_preview_toggle.dart';
import 'sort_icon_button.dart';

/// App name, the greeting line and the sort button.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.attentionCount,
    required this.onOpenSort,
  });

  final int attentionCount;
  final VoidCallback onOpenSort;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        8,
        AppDimens.screenPadding,
        12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.appName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.homeGreeting(attentionCount),
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const LanguagePreviewToggle(),
          const SizedBox(width: 8),
          SortIconButton(onPressed: onOpenSort, tooltip: strings.sortTitle),
        ],
      ),
    );
  }
}
