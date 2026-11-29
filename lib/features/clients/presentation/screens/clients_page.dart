import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/coming_soon_view.dart';
import '../../../../core/widgets/page_title_header.dart';

/// Placeholder until the clients feature is built.
class ClientsPage extends StatelessWidget {
  const ClientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageTitleHeader(title: strings.clientsTab),
            Expanded(
              child: ComingSoonView(
                icon: Icons.people_alt_outlined,
                message: strings.clientsComingSoon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
