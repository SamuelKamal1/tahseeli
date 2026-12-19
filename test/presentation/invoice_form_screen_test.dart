import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/widgets/app_snack_bar.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/client.dart';
import 'package:tahseeli/features/invoice_form/presentation/widgets/add_client_sheet.dart';

import '../support/fake_repositories.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;
  late InMemoryPaymentRepository payments;
  late InMemorySettingsRepository settings;

  setUp(() {
    clients = InMemoryClientRepository(const [Client(id: 1, name: 'Sara')]);
    invoices = InMemoryInvoiceRepository();
    payments = InMemoryPaymentRepository();
    settings = InMemorySettingsRepository();
  });

  Future<void> pumpApp(WidgetTester tester) async {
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
    // The app opens on Home; the form is behind the add button.
    await tester.tap(find.byTooltip('فاتورة جديدة'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty save shows both errors and stores nothing', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('فاتورة جديدة'), findsOneWidget);
    await tester.tap(find.text('حفظ الفاتورة'));
    await tester.pumpAndSettle();
    expect(find.text('المبلغ مطلوب'), findsOneWidget);
    expect(find.text('اختار العميل'), findsOneWidget);
    expect(invoices.items, isEmpty);
  });

  testWidgets('an amount error clears as soon as the amount is valid', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('حفظ الفاتورة'));
    await tester.pumpAndSettle();
    expect(find.text('المبلغ مطلوب'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '10');
    await tester.pumpAndSettle();
    expect(find.text('المبلغ مطلوب'), findsNothing);
  });

  testWidgets('saving an invoice closes the form and returns to Home', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('اختار عميل أو ضيف جديد...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sara'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '2500.5');
    await tester.pump();
    await tester.tap(find.text('حفظ الفاتورة'));
    await tester.pumpAndSettle();

    expect(invoices.items, hasLength(1));
    expect(invoices.items.values.single.amountMinor, 250050);
    expect(invoices.items.values.single.clientId, 1);
    expect(find.text('تم حفظ الفاتورة'), findsOneWidget);
    // The form is gone, so Home is on screen again.
    expect(find.text('حفظ الفاتورة'), findsNothing);
  });

  testWidgets('a new client can be added from the picker', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('اختار عميل أو ضيف جديد...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة عميل جديد'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب اسم العميل'), findsOneWidget);

    await tester.enterText(
      find
          .descendant(
            of: find.byType(AddClientSheet),
            matching: find.byType(TextField),
          )
          .first,
      'Adam',
    );
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    expect(find.text('Adam'), findsOneWidget);
    expect((await clients.getAll()).map((c) => c.name), contains('Adam'));
  });

  testWidgets('a snackbar shows above the save button, not over it', (
    tester,
  ) async {
    invoices.failOnSave = true;
    await pumpApp(tester);
    await tester.tap(find.text('اختار عميل أو ضيف جديد...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sara'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '100');
    await tester.pump();
    await tester.tap(find.text('حفظ الفاتورة'));
    await tester.pumpAndSettle();

    expect(find.text('معرفناش نحفظ الفاتورة، جرب تاني'), findsOneWidget);
    final snackBar = tester.getRect(find.byType(AppSnackBar));
    final button = tester.getRect(find.text('حفظ الفاتورة'));
    expect(snackBar.bottom, lessThan(button.top));
  });
}
