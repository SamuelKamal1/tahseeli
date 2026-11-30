import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/features/clients/presentation/screens/clients_view.dart';
import 'package:tahseeli/features/clients/presentation/widgets/client_row.dart';
import 'package:tahseeli/features/invoice_form/presentation/widgets/add_client_sheet.dart';

import '../support/fake_repositories.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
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
    await tester.tap(find.text('العملاء'));
    await tester.pumpAndSettle();
  }

  testWidgets('the header counts the clients and what they owe', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('8 عملاء · إجمالي مستحق 20,500 ج.م'), findsOneWidget);
  });

  testWidgets('a row shows the open invoices and the outstanding amount', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.textContaining('أحمد سامي'), findsOneWidget);
    expect(find.text('فاتورتين مفتوحتين'), findsOneWidget);
    expect(find.text('6,000 ج.م'), findsOneWidget);
    expect(find.text('3 فواتير مفتوحة · متأخر'), findsOneWidget);
    expect(find.text('12,000 ج.م'), findsOneWidget);
    expect(find.text('مفيش فواتير مفتوحة'), findsWidgets);
    expect(find.byType(ClientRow), findsWidgets);
  });

  testWidgets('the search keeps only the matching client', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'مدار');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('شركة مدار'), findsOneWidget);
    expect(find.textContaining('أحمد سامي'), findsNothing);
  });

  testWidgets('a search with no match shows the empty state', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsNothing);
    expect(find.text('مفيش عميل بالاسم ده'), findsOneWidget);
  });

  testWidgets('the search finds the name however the hamza is typed', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'احمد');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('أحمد سامي'), findsOneWidget);
  });

  testWidgets('the search ignores latin case', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'SARAH');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('Sarah M.'), findsOneWidget);
  });

  testWidgets('the add button adds a client with nothing owed', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('إضافة عميل'));
    await tester.pumpAndSettle();
    expect(find.byType(AddClientSheet), findsOneWidget);

    await tester.enterText(
      find
          .descendant(
            of: find.byType(AddClientSheet),
            matching: find.byType(TextField),
          )
          .first,
      'منى حسن',
    );
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('منى حسن'), findsOneWidget);
    expect(find.text('9 عملاء · إجمالي مستحق 20,500 ج.م'), findsOneWidget);
  });

  testWidgets('the add sheet refuses an empty name', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('إضافة عميل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    expect(find.text('اكتب اسم العميل'), findsOneWidget);
    expect(find.byType(AddClientSheet), findsOneWidget);
    expect(find.text('8 عملاء · إجمالي مستحق 20,500 ج.م'), findsOneWidget);
  });

  testWidgets('with no clients at all the empty state invites the first one', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: [
          AppStrings.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: ClientsView(
          clients: const [],
          totalClients: 0,
          outstandingMinor: 0,
          onQueryChanged: (_) {},
          onAddClient: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لسه مفيش عملاء'), findsOneWidget);
    expect(find.text('ابدأ بإضافة أول عميل من الزرار فوق'), findsOneWidget);
    expect(find.text('مفيش عملاء'), findsOneWidget);
  });
}
