import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/core/theme/app_theme.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_summary.dart';
import 'package:tahseeli/features/contracts/presentation/demo/demo_contracts.dart';
import 'package:tahseeli/features/contracts/presentation/screens/contract_form_screen.dart';
import 'package:tahseeli/features/contracts/presentation/screens/contracts_view.dart';
import 'package:tahseeli/features/contracts/presentation/widgets/contract_row.dart';

import '../../support/fake_repositories.dart';

void main() {
  Widget localized(Widget home, {Locale locale = const Locale('ar')}) {
    return MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: home,
    );
  }

  Widget list({List<ContractSummary>? contracts}) => ContractsView(
    contracts: contracts ?? DemoContracts.contracts,
    onNewContract: () {},
  );

  testWidgets('shows every contract with its client and amount', (
    tester,
  ) async {
    await tester.pumpWidget(localized(list()));
    await tester.pumpAndSettle();

    expect(find.byType(ContractRow), findsNWidgets(3));
    expect(find.textContaining('تصميم هوية بصرية'), findsOneWidget);
    expect(find.textContaining('شركة مدار'), findsOneWidget);
    expect(find.text('12,000 ج.م'), findsOneWidget);
    expect(find.text('موقّع'), findsOneWidget);
  });

  testWidgets('says so while there are no contracts', (tester) async {
    await tester.pumpWidget(localized(list(contracts: const [])));
    await tester.pumpAndSettle();

    expect(find.byType(ContractRow), findsNothing);
    expect(find.text('مفيش عقود لسه'), findsOneWidget);
  });

  testWidgets('picking a clause counts it in the hint', (tester) async {
    await tester.pumpWidget(localized(const ContractFormScreen()));
    await tester.pumpAndSettle();

    expect(find.text('مفيش شروط مختارة'), findsOneWidget);

    await tester.tap(find.text('يتم الدفع خلال 15 يوم من تسليم العمل'));
    await tester.pumpAndSettle();
    expect(find.text('شرط واحد مختار'), findsOneWidget);

    await tester.tap(find.text('دفعة مقدمة 50% قبل بدء العمل'));
    await tester.pumpAndSettle();
    expect(find.text('2 شروط مختارة'), findsOneWidget);

    await tester.tap(find.text('يتم الدفع خلال 15 يوم من تسليم العمل'));
    await tester.pumpAndSettle();
    expect(find.text('شرط واحد مختار'), findsOneWidget);
  });

  testWidgets('writes the form in English too', (tester) async {
    await tester.pumpWidget(
      localized(const ContractFormScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('New contract'), findsOneWidget);
    expect(find.text('Pick the terms that fit the job'), findsOneWidget);
    expect(
      find.text('Payment is due within 15 days of delivery'),
      findsOneWidget,
    );
    expect(find.text('Preview contract'), findsOneWidget);
  });

  testWidgets('the contracts tab opens the new-contract form', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TahseeliApp(
        clientRepository: InMemoryClientRepository(),
        invoiceRepository: InMemoryInvoiceRepository(),
        paymentRepository: InMemoryPaymentRepository(),
        settingsRepository: InMemorySettingsRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('العقود'));
    await tester.pumpAndSettle();
    expect(find.byType(ContractRow), findsNWidgets(3));

    await tester.tap(find.byTooltip('عقد جديد'));
    await tester.pumpAndSettle();
    expect(find.text('عقد جديد'), findsOneWidget);
    expect(find.text('اختار الشروط اللي تناسب الشغلانة'), findsOneWidget);
  });
}
