import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';

/// Reloads Home whenever it comes back into view.
///
/// Home is kept alive in the tab frame, so an invoice made on another tab (for
/// example from a contract) would otherwise wait for a manual reload.
class HomeTabActivator extends StatefulWidget {
  const HomeTabActivator({
    super.key,
    required this.isActive,
    required this.child,
  });

  final bool isActive;
  final Widget child;

  @override
  State<HomeTabActivator> createState() => _HomeTabActivatorState();
}

class _HomeTabActivatorState extends State<HomeTabActivator> {
  @override
  void didUpdateWidget(HomeTabActivator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      context.read<HomeBloc>().add(const HomeReloadRequested());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
