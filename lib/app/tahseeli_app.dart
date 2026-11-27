import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../features/invoice_form/domain/repositories/client_repository.dart';
import '../features/invoice_form/domain/repositories/invoice_repository.dart';
import '../features/invoice_form/presentation/screens/invoice_form_page.dart';
import 'language_preview_toggle.dart';

class TahseeliApp extends StatefulWidget {
  const TahseeliApp({
    super.key,
    required this.clientRepository,
    required this.invoiceRepository,
  });

  final ClientRepository clientRepository;
  final InvoiceRepository invoiceRepository;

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
        builder: (context, child) {
          if (!kDebugMode) return child!;
          return Stack(
            children: [
              child!,
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + 10,
                end: 20,
                child: LanguagePreviewToggle(
                  locale: _locale,
                  onChanged: (l) => setState(() => _locale = l),
                ),
              ),
            ],
          );
        },
        home: const InvoiceFormPage(),
      ),
    );
  }
}
