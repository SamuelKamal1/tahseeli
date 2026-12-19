import 'package:material_ui/material_ui.dart';

import '../features/clients/presentation/screens/clients_page.dart';
import '../features/contracts/presentation/screens/contracts_page.dart';
import '../features/home/presentation/screens/home_page.dart';
import 'navigation/app_tab.dart';
import 'widgets/app_bottom_nav.dart';

/// The three-tab frame around the app. Clients and Contracts are placeholders
/// until their features are built.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _tab = AppTab.home;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab.index,
        children: [
          HomePage(isActive: _tab == AppTab.home),
          ClientsPage(isActive: _tab == AppTab.clients),
          ContractsPage(isActive: _tab == AppTab.contracts),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        current: _tab,
        onSelected: (tab) => setState(() => _tab = tab),
      ),
    );
  }
}
