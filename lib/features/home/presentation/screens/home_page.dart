import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/load_home_data.dart';
import '../../domain/usecases/record_payment.dart';
import '../../domain/usecases/save_usd_rate.dart';
import '../../domain/usecases/undo_payment.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../widgets/home_tab_activator.dart';
import 'home_screen.dart';

/// Home tab: builds the bloc from the repositories the app provides.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.isActive = true});

  /// False while another tab is showing, so Home reloads when it returns.
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (context) => HomeBloc(
        loadHomeData: LoadHomeData(
          invoiceRepository: context.read<InvoiceRepository>(),
          clientRepository: context.read<ClientRepository>(),
          paymentRepository: context.read<PaymentRepository>(),
          settingsRepository: context.read<SettingsRepository>(),
        ),
        recordPayment: RecordPayment(context.read<PaymentRepository>()),
        undoPayment: UndoPayment(context.read<PaymentRepository>()),
        saveUsdRate: SaveUsdRate(context.read<SettingsRepository>()),
      )..add(const HomeStarted()),
      child: HomeTabActivator(isActive: isActive, child: const HomeScreen()),
    );
  }
}
