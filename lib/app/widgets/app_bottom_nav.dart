import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../navigation/app_tab.dart';
import 'app_bottom_nav_item.dart';

/// Home / Clients / Contracts bar.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final AppTab current;
  final ValueChanged<AppTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                for (final tab in AppTab.values)
                  Expanded(
                    child: AppBottomNavItem(
                      icon: _icon(tab),
                      label: _label(strings, tab),
                      selected: tab == current,
                      onTap: () => onSelected(tab),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _icon(AppTab tab) => switch (tab) {
    AppTab.home => Icons.home_outlined,
    AppTab.clients => Icons.people_alt_outlined,
    AppTab.contracts => Icons.description_outlined,
  };

  String _label(AppStrings strings, AppTab tab) => switch (tab) {
    AppTab.home => strings.homeTab,
    AppTab.clients => strings.clientsTab,
    AppTab.contracts => strings.contractsTab,
  };
}
