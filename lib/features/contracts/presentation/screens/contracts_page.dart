import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/coming_soon_view.dart';
import '../../../../core/widgets/page_title_header.dart';

/// Placeholder until the contracts feature is built.
class ContractsPage extends StatelessWidget {
  const ContractsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageTitleHeader(title: strings.contractsTab),
            Expanded(
              child: ComingSoonView(
                icon: Icons.description_outlined,
                message: strings.contractsComingSoon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
