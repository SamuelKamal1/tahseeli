import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/language_preview_toggle.dart';
import 'rate_icon_button.dart';
import 'sort_icon_button.dart';

/// App name, the greeting line and the header buttons.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.attentionCount,
    required this.onOpenSort,
    this.onOpenRate,
  });

  final int attentionCount;
  final VoidCallback onOpenSort;

  /// Opens the USD rate sheet. Hidden when null.
  final VoidCallback? onOpenRate;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.appName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
              ),
              const LanguagePreviewToggle(),
              if (onOpenRate != null) ...[
                const SizedBox(width: 8),
                RateIconButton(
                  onPressed: onOpenRate!,
                  tooltip: strings.usdRateButton,
                ),
              ],
              const SizedBox(width: 8),
              SortIconButton(onPressed: onOpenSort, tooltip: strings.sortTitle),
            ],
          ),
          const SizedBox(height: 2),
          // The greeting keeps the full width so it stays on one line in both
          // languages now that the header holds three buttons.
          Text(
            strings.homeGreeting(attentionCount),
            style: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
