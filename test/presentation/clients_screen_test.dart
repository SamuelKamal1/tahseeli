import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/app/widgets/app_bottom_nav.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/clients/presentation/widgets/client_row.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/presentation/widgets/add_client_sheet.dart';

import '../support/fake_repositories.dart';
import '../support/home_seed.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;
  late InMemoryPaymentRepository payments;
  late InMemorySettingsRepository settings;

  setUp(() async {
    clients = InMemoryClientRepository();
    invoices = InMemoryInvoiceRepository();
    payments = InMemoryPaymentRepository();
    settings = InMemorySettingsRepository();
  });

  /// The Home sample business: 7 clients, 16,500 pounds owed, 300 dollars owed
  /// on one of them, and one client overdue.
  Future<void> seed() => seedHome(
    clients: clients,
    invoices: invoices,
    payments: payments,
    today: dateOnly(DateTime.now()),
  );

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TahseeliApp(
        clientRepository: clients,
        invoiceRepository: invoices,
        paymentRepository: payments,
        settingsRepository: settings,
        contractRepository: InMemoryContractRepository(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Taps the bottom navigation, so the tab label never clashes with a screen
  /// title that reads the same.
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openClients(WidgetTester tester) => tapTab(tester, 'العملاء');

  Future<void> pumpClients(WidgetTester tester) async {
    await pumpApp(tester);
    await openClients(tester);
  }

  testWidgets('the header counts the clients and the pounds they owe', (
    tester,
  ) async {
    await seed();
    await pumpClients(tester);

    expect(find.text('7 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);
  });

  testWidgets('a row shows the open invoices and what is left to collect', (
    tester,
  ) async {
    await seed();
    await pumpClients(tester);

    expect(find.textContaining('أحمد سامي'), findsOneWidget);
    expect(find.text('فاتورة مفتوحة'), findsWidgets);
    expect(find.text('6,000 ج.م'), findsOneWidget);
    // 12,000 minus the 4,000 already paid, and the due date has passed.
    expect(find.text('فاتورة مفتوحة · متأخر'), findsWidgets);
    expect(find.text('8,000 ج.م'), findsOneWidget);
  });

  testWidgets('a client who paid in full shows no open invoices', (
    tester,
  ) async {
    await seed();
    await pumpClients(tester);

    expect(find.textContaining('Sarah M.'), findsOneWidget);
    expect(find.text('مفيش فواتير مفتوحة'), findsWidgets);
  });

  testWidgets('a client who owes dollars shows dollars', (tester) async {
    await seed();
    await pumpClients(tester);

    expect(find.textContaining('Yara Design'), findsOneWidget);
    expect(find.text(r'$300'), findsOneWidget);
  });

  testWidgets('a client who owes both currencies shows both', (tester) async {
    await seed();
    final today = dateOnly(DateTime.now());
    final ahmed = (await clients.getAll()).firstWhere(
      (client) => client.name == 'أحمد سامي',
    );
    invoices.items[9] = Invoice(
      id: 9,
      clientId: ahmed.id,
      amountMinor: 15000,
      currency: Currency.usd,
      description: 'Work',
      dueDate: today.add(const Duration(days: 4)),
      autoReminder: true,
      createdAt: today,
    );

    await pumpClients(tester);

    expect(find.text('6,000 ج.م'), findsOneWidget);
    expect(find.text(r'$150'), findsOneWidget);
  });

  testWidgets('the search keeps only the matching client', (tester) async {
    await seed();
    await pumpClients(tester);

    await tester.enterText(find.byType(TextField), 'مدار');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('شركة مدار'), findsOneWidget);
    // The header still counts every client.
    expect(find.text('7 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);
  });

  testWidgets('a search with no match shows the empty state', (tester) async {
    await seed();
    await pumpClients(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsNothing);
    expect(find.text('مفيش عميل بالاسم ده'), findsOneWidget);
  });

  testWidgets('the search finds the name however the hamza is typed', (
    tester,
  ) async {
    await seed();
    await pumpClients(tester);

    await tester.enterText(find.byType(TextField), 'احمد');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('أحمد سامي'), findsOneWidget);
  });

  testWidgets('the search ignores latin case', (tester) async {
    await seed();
    await pumpClients(tester);

    await tester.enterText(find.byType(TextField), 'SARAH');
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('Sarah M.'), findsOneWidget);
  });

  testWidgets('the add button stores the client and shows it', (tester) async {
    await seed();
    await pumpClients(tester);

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

    expect(find.text('تم إضافة العميل'), findsOneWidget);
    expect(find.text('8 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);
    final stored = await clients.getAll();
    expect(stored, hasLength(8));
    expect(stored.map((client) => client.name), contains('منى حسن'));

    // The list is lazy, so the new row is searched for instead of scrolled to.
    await tester.enterText(find.byType(TextField), 'منى');
    await tester.pumpAndSettle();
    expect(find.byType(ClientRow), findsOneWidget);
    expect(find.textContaining('منى حسن'), findsOneWidget);
    expect(find.text('مفيش فواتير مفتوحة'), findsOneWidget);
  });

  testWidgets('a client added stays after the app is opened again', (
    tester,
  ) async {
    await seed();
    await pumpClients(tester);

    await tester.tap(find.byTooltip('إضافة عميل'));
    await tester.pumpAndSettle();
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

    // A fresh widget tree over the same storage, the way a restart behaves.
    await pumpApp(tester);
    await openClients(tester);

    expect(find.text('8 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'منى');
    await tester.pumpAndSettle();
    expect(find.textContaining('منى حسن'), findsOneWidget);
  });

  testWidgets('a failed add shows an error and adds nothing', (tester) async {
    await seed();
    clients.failOnAdd = true;
    await pumpClients(tester);

    await tester.tap(find.byTooltip('إضافة عميل'));
    await tester.pumpAndSettle();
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

    expect(find.text('معرفناش نضيف العميل، جرب تاني'), findsOneWidget);
    expect(find.textContaining('منى حسن'), findsNothing);
    expect(find.text('7 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);
    expect(await clients.getAll(), hasLength(7));
  });

  testWidgets('a failed read shows retry and recovers', (tester) async {
    await seed();
    clients.failOnGetAll = true;
    await pumpClients(tester);

    expect(find.text('معرفناش نفتح البيانات'), findsOneWidget);
    expect(find.byType(ClientRow), findsNothing);

    clients.failOnGetAll = false;
    await tester.tap(find.text('حاول تاني'));
    await tester.pumpAndSettle();

    expect(find.byType(ClientRow), findsWidgets);
    expect(find.text('7 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);
  });

  testWidgets('coming back to the tab picks up a new invoice', (tester) async {
    await seed();
    await pumpClients(tester);
    expect(find.text('7 عملاء · إجمالي مستحق 16,500 ج.م'), findsOneWidget);

    // An invoice added while the user was on another tab.
    await tapTab(tester, 'الرئيسية');
    final ahmed = (await clients.getAll()).firstWhere(
      (client) => client.name == 'أحمد سامي',
    );
    final today = dateOnly(DateTime.now());
    invoices.items[9] = Invoice(
      id: 9,
      clientId: ahmed.id,
      amountMinor: 500000,
      currency: Currency.egp,
      description: 'Work',
      dueDate: today.add(const Duration(days: 5)),
      autoReminder: true,
      createdAt: today,
    );
    await tapTab(tester, 'العملاء');

    expect(find.text('7 عملاء · إجمالي مستحق 21,500 ج.م'), findsOneWidget);
  });

  testWidgets('with no clients at all the empty state invites the first one', (
    tester,
  ) async {
    await pumpClients(tester);

    expect(find.text('لسه مفيش عملاء'), findsOneWidget);
    expect(find.text('ابدأ بإضافة أول عميل من الزرار فوق'), findsOneWidget);
    expect(find.text('مفيش عملاء'), findsOneWidget);
  });

  testWidgets('the tab reads in English after the language toggle', (
    tester,
  ) async {
    await seed();
    await pumpApp(tester);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tapTab(tester, 'Clients');

    expect(find.text('Search clients…'), findsOneWidget);
    expect(find.text('7 clients · EGP 16,500 outstanding'), findsOneWidget);
    expect(find.text('EGP 6,000'), findsOneWidget);
    expect(find.text('No open invoices'), findsWidgets);
  });
}
