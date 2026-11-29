import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/features/home/domain/entities/home_summary.dart';
import 'package:tahseeli/features/home/presentation/widgets/home_summary_section.dart';
import 'package:tahseeli/features/home/presentation/widgets/invoice_filter_chips.dart';

import '../support/fake_repositories.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;

  setUp(() {
    clients = InMemoryClientRepository();
    invoices = InMemoryInvoiceRepository();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TahseeliApp(clientRepository: clients, invoiceRepository: invoices),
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
    expect(find.text('21,750 ج.م'), findsOneWidget);
    expect(find.text('+18% عن الشهر اللي فات'), findsOneWidget);
    expect(find.text('مستحقات قريبة'), findsWidgets);
    // USD gets its own card, not a line inside the EGP cards.
    expect(find.text('بالدولار'), findsOneWidget);
    expect(find.text(r'$300'), findsNWidgets(2));
    expect(find.text(r'$450'), findsOneWidget);
    expect(find.text('أحمد سامي'), findsOneWidget);
    expect(find.text('شركة مدار'), findsOneWidget);
  });

  testWidgets('the overdue chip keeps only overdue invoices', (tester) async {
    await pumpApp(tester);

    await tester.tap(chip('متأخر'));
    await tester.pumpAndSettle();

    expect(find.text('شركة مدار'), findsOneWidget);
    expect(find.text('أحمد سامي'), findsNothing);
  });

  testWidgets('the paid chip shows the paid invoices', (tester) async {
    await pumpApp(tester);

    await tester.tap(chip('مدفوع'));
    await tester.pumpAndSettle();

    expect(find.text('Sarah M.'), findsOneWidget);
    expect(find.text('كريم عادل'), findsOneWidget);
    expect(find.text('هلا ماركتنج'), findsOneWidget);
    expect(find.text('شركة مدار'), findsNothing);
  });

  testWidgets('the add button opens the invoice form', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('فاتورة جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('فاتورة جديدة'), findsOneWidget);
    expect(find.text('حفظ الفاتورة'), findsOneWidget);
  });

  testWidgets('the bottom navigation opens the clients placeholder', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('العملاء'));
    await tester.pumpAndSettle();
    expect(find.text('شاشة العملاء لسه بتتبني'), findsOneWidget);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('أحمد سامي'), findsOneWidget);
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
}
