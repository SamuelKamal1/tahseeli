import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/home/domain/entities/home_summary.dart';
import 'package:tahseeli/features/home/presentation/bloc/home_bloc.dart';
import 'package:tahseeli/features/home/presentation/screens/home_view.dart';
import 'package:tahseeli/features/home/presentation/widgets/home_summary_section.dart';
import 'package:tahseeli/features/home/presentation/widgets/invoice_filter_chips.dart';
import 'package:tahseeli/features/home/presentation/widgets/record_payment_button.dart';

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
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: dateOnly(DateTime.now()),
    );
  });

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

  Finder chip(String label) => find.descendant(
    of: find.byType(InvoiceFilterChips),
    matching: find.text(label),
  );

  testWidgets('home shows the greeting, the summary cards and the rows', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('تحصيلي'), findsOneWidget);
    expect(
      find.text('أهلاً سامويل، عندك 4 فواتير محتاجة متابعة'),
      findsOneWidget,
    );
    expect(find.text('8,500 ج.م'), findsOneWidget);
    // 8,000 left on the partially paid invoice.
    expect(find.text('8,000 ج.م'), findsWidgets);
    expect(find.text('25,750 ج.م'), findsOneWidget);
    expect(find.text('+40% عن الشهر اللي فات'), findsOneWidget);
    expect(find.text('مستحقات قريبة'), findsWidgets);
    // USD gets its own card, not a line inside the EGP cards.
    expect(find.text('بالدولار'), findsOneWidget);
    expect(find.text(r'$300'), findsWidgets);
    expect(find.text(r'$450'), findsOneWidget);
    expect(find.textContaining('شركة مدار'), findsOneWidget);
    expect(find.byType(RecordPaymentButton), findsWidgets);
  });

  testWidgets('the overdue chip keeps only overdue invoices', (tester) async {
    await pumpApp(tester);

    await tester.tap(chip('متأخر'));
    await tester.pumpAndSettle();

    expect(find.textContaining('شركة مدار'), findsOneWidget);
    expect(find.textContaining('أحمد سامي'), findsNothing);
  });

  testWidgets('the paid chip shows the paid invoices', (tester) async {
    await pumpApp(tester);

    await tester.tap(chip('مدفوع'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sarah M.'), findsOneWidget);
    expect(find.textContaining('كريم عادل'), findsOneWidget);
    expect(find.textContaining('هلا ماركتنج'), findsWidgets);
    expect(find.textContaining('شركة مدار'), findsNothing);
  });

  testWidgets('a partial payment shows what is left of the invoice', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('من 12,000 ج.م'), findsOneWidget);
  });

  testWidgets('recording a payment updates the numbers and offers undo', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(RecordPaymentButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد الدفع'));
    await tester.pumpAndSettle();

    // The first open row is the partially paid one: paying the rest settles it.
    expect(find.text('تم تسجيل دفعة 8,000 ج.م'), findsOneWidget);
    expect(find.text('تراجع'), findsOneWidget);
    expect(payments.items, hasLength(6));

    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(payments.items, hasLength(5));
  });

  testWidgets('the add button opens the invoice form', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('فاتورة جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('فاتورة جديدة'), findsOneWidget);
    expect(find.text('حفظ الفاتورة'), findsOneWidget);
  });

  testWidgets('the bottom navigation opens the clients tab', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('العملاء'));
    await tester.pumpAndSettle();
    expect(find.text('دوّر على عميل…'), findsOneWidget);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.textContaining('شركة مدار'), findsOneWidget);
  });

  testWidgets('the USD card is not built when there are no USD invoices', (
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
        home: const Scaffold(
          body: HomeSummarySection(
            summary: HomeSummary(
              dueSoonTotalMinor: 850000,
              dueSoonCount: 2,
              overdueTotalMinor: 1200000,
              overdueCount: 1,
              collectedThisMonthMinor: 2175000,
              collectedChangePercent: 18,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('بالدولار'), findsNothing);
    expect(find.text('8,500 ج.م'), findsOneWidget);
  });

  testWidgets('the debug toggle switches the screen to English', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(
      find.text('Hi Samuel, 4 invoices need your attention'),
      findsOneWidget,
    );
    expect(find.text('EGP 8,500'), findsOneWidget);
    expect(find.text('Due soon'), findsWidgets);
  });

  testWidgets('the payment sheet stays above the keyboard', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(RecordPaymentButton).first);
    await tester.pumpAndSettle();

    // The keyboard comes up while he types in the amount field.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    const keyboardHeight = 900 / 3;
    final keyboardTop = 2532 / 3 - keyboardHeight;
    expect(
      tester.getRect(find.text('تأكيد الدفع')).bottom,
      lessThan(keyboardTop),
    );
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThan(keyboardTop),
    );
  });

  testWidgets('a saved new invoice is on Home as soon as the form closes', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('فاتورة جديدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختار عميل أو ضيف جديد...'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('أحمد سامي'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pump();
    await tester.tap(find.text('حفظ الفاتورة'));
    await tester.pumpAndSettle();

    expect(find.text('تم حفظ الفاتورة'), findsOneWidget);
    final bloc = BlocProvider.of<HomeBloc>(
      tester.element(find.byType(HomeView)),
    );
    expect(
      bloc.state.invoices.map((invoice) => invoice.amountMinor),
      contains(123400),
    );
  });
}
