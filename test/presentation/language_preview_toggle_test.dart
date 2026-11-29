import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/widgets/language_preview_toggle.dart';
import 'package:tahseeli/features/home/presentation/widgets/invoice_card.dart';
import 'package:tahseeli/features/home/presentation/widgets/invoice_sort_sheet.dart';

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

  testWidgets('the toggle sits in the top bar, clear of the invoice list', (
    tester,
  ) async {
    await pumpApp(tester);

    final toggle = find.byType(LanguagePreviewToggle);
    expect(toggle, findsOneWidget);

    final toggleRect = tester.getRect(toggle);
    final firstCard = tester.getRect(find.byType(InvoiceCard).first);
    expect(toggleRect.bottom, lessThan(firstCard.top));
  });

  testWidgets('the sort sheet opens without the toggle covering it', (
    tester,
  ) async {
    await pumpApp(tester);
    final toggleRect = tester.getRect(find.byType(LanguagePreviewToggle));

    await tester.tap(find.byTooltip('ترتيب الفواتير'));
    await tester.pumpAndSettle();

    final sheet = find.byType(InvoiceSortSheet);
    expect(sheet, findsOneWidget);
    expect(tester.getRect(sheet).top, greaterThan(toggleRect.bottom));
  });

  testWidgets('tapping the toggle switches the whole app to English', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('EN'), findsOneWidget);

    await tester.tap(find.byType(LanguagePreviewToggle));
    await tester.pumpAndSettle();

    expect(find.text('عربي'), findsOneWidget);
    expect(find.textContaining('need your attention'), findsOneWidget);
  });
}
