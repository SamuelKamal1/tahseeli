import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/l10n/language_preview_scope.dart';
import '../core/theme/app_theme.dart';
import '../features/contracts/domain/repositories/contract_repository.dart';
import '../features/home/domain/repositories/payment_repository.dart';
import '../features/home/domain/repositories/settings_repository.dart';
import '../features/invoice_form/domain/repositories/client_repository.dart';
import '../features/invoice_form/domain/repositories/invoice_repository.dart';
import 'app_shell.dart';

class TahseeliApp extends StatefulWidget {
  const TahseeliApp({
    super.key,
    required this.clientRepository,
    required this.invoiceRepository,
    required this.paymentRepository,
    required this.settingsRepository,
    required this.contractRepository,
  });

  final ClientRepository clientRepository;
  final InvoiceRepository invoiceRepository;
  final PaymentRepository paymentRepository;
  final SettingsRepository settingsRepository;
  final ContractRepository contractRepository;

  @override
  State<TahseeliApp> createState() => _TahseeliAppState();
}

class _TahseeliAppState extends State<TahseeliApp> {
  Locale _locale = const Locale('ar');

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ClientRepository>.value(
          value: widget.clientRepository,
        ),
        RepositoryProvider<InvoiceRepository>.value(
          value: widget.invoiceRepository,
        ),
        RepositoryProvider<PaymentRepository>.value(
          value: widget.paymentRepository,
        ),
        RepositoryProvider<SettingsRepository>.value(
          value: widget.settingsRepository,
        ),
        RepositoryProvider<ContractRepository>.value(
          value: widget.contractRepository,
        ),
      ],
      child: MaterialApp(
        title: 'Tahseeli',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: _locale,
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: [
          AppStrings.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => LanguagePreviewScope(
          locale: _locale,
          onLocaleChanged: (locale) => setState(() => _locale = locale),
          child: child!,
        ),
        home: const AppShell(),
      ),
    );
  }
}
