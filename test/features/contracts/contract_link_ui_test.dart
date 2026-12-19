import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_draft.dart';
import 'package:tahseeli/core/widgets/back_icon_button.dart';
import 'package:tahseeli/core/widgets/directional_chevron.dart';
import 'package:tahseeli/features/contracts/presentation/screens/contracts_view.dart';
import 'package:tahseeli/features/contracts/presentation/widgets/contract_form_body.dart';
import 'package:tahseeli/features/home/presentation/widgets/invoice_card.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

import '../../support/fake_repositories.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;
  late InMemoryContractRepository contracts;

  setUp(() {
    clients = InMemoryClientRepository();
    invoices = InMemoryInvoiceRepository();
    contracts = InMemoryContractRepository();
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
        paymentRepository: InMemoryPaymentRepository(),
        settingsRepository: InMemorySettingsRepository(),
        contractRepository: contracts,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<int> storedContract(
    int clientId, {
    String title = 'تصميم هوية بصرية',
  }) async {
    final contract = await contracts.add(
      ContractDraft(
        clientId: clientId,
        title: title,
        amountMinor: 1200000,
        currency: Currency.egp,
        clauses: const [],
      ),
    );
    return contract.id;
  }

  Future<int> storedInvoice(int clientId) async {
    final invoice = await invoices.save(
      Invoice(
        clientId: clientId,
        amountMinor: 1200000,
        currency: Currency.egp,
        description: 'تطوير تطبيق',
        dueDate: dateOnly(DateTime.now()),
        autoReminder: true,
        createdAt: DateTime.now(),
      ),
    );
    return invoice.id!;
  }

  testWidgets('a contract row makes its invoice and shows the number', (
    tester,
  ) async {
    final client = await clients.add(name: 'شركة مدار');
    contracts.clientNames[client.id] = 'شركة مدار';
    await storedContract(client.id);
    await pumpApp(tester);

    await tester.tap(find.text('العقود'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعمل فاتورة'));
    await tester.pumpAndSettle();
    expect(find.text('فاتورة من العقد'), findsOneWidget);
    await tester.tap(find.text('اعمل الفاتورة'));
    await tester.pumpAndSettle();

    expect(find.text('تم إنشاء الفاتورة من العقد'), findsOneWidget);
    // The row names the invoice next to its number.
    final invoiceLine = find.textContaining('فاتورة #');
    expect(invoiceLine, findsOneWidget);
    expect(tester.widget<Text>(invoiceLine).data, contains('تصميم هوية بصرية'));
    expect(await invoices.getAll(), hasLength(1));
    expect((await invoices.getAll()).single.dueDate, dateOnly(DateTime.now()));
    final invoice = (await invoices.getAll()).single;
    expect(invoice.amountMinor, 1200000);
    expect(invoice.description, 'تصميم هوية بصرية');
  });

  testWidgets('an invoice links to a contract of the same client', (
    tester,
  ) async {
    final client = await clients.add(name: 'شركة مدار');
    contracts.clientNames[client.id] = 'شركة مدار';
    await storedContract(client.id);
    await storedInvoice(client.id);
    await pumpApp(tester);

    // Home opens the invoice detail.
    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    expect(find.text('مفيش عقد مرتبط'), findsOneWidget);

    await tester.tap(find.text('اربط بعقد'));
    await tester.pumpAndSettle();
    expect(find.text('اربط الفاتورة بعقد'), findsOneWidget);
    await tester.tap(find.textContaining('تصميم هوية بصرية').last);
    await tester.pumpAndSettle();

    expect(find.text('تم ربط الفاتورة بالعقد'), findsOneWidget);
    expect(find.text('مفيش عقد مرتبط'), findsNothing);
    expect(find.textContaining('تصميم هوية بصرية'), findsWidgets);
  });

  testWidgets('the new-contract form opens filled from the invoice', (
    tester,
  ) async {
    final client = await clients.add(name: 'شركة مدار');
    contracts.clientNames[client.id] = 'شركة مدار';
    await storedInvoice(client.id);
    await pumpApp(tester);

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('اربط بعقد'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('عقد جديد'));
    await tester.pumpAndSettle();

    // The client is the invoice's, and it is locked: no chevron to change it.
    expect(find.textContaining('شركة مدار'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(ContractFormBody),
        matching: find.byType(DirectionalChevron),
      ),
      findsNothing,
    );

    // The title comes from the invoice description, the money from the invoice.
    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields[0].controller?.text, 'تطوير تطبيق');
    expect(fields[1].controller?.text, '12000');
    expect(find.text('ج.م'), findsWidgets);
  });

  testWidgets('an invoice made from a contract shows on Home straight away', (
    tester,
  ) async {
    final client = await clients.add(name: 'شركة مدار');
    contracts.clientNames[client.id] = 'شركة مدار';
    await storedContract(client.id, title: 'عقد تصميم');
    await pumpApp(tester);

    await tester.tap(find.text('العقود'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعمل فاتورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعمل الفاتورة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceCard), findsOneWidget);
    expect(find.textContaining('عقد تصميم'), findsWidgets);
  });

  testWidgets(
    'a contract made from an invoice shows on the contracts tab at once',
    (tester) async {
      final client = await clients.add(name: 'شركة مدار');
      contracts.clientNames[client.id] = 'شركة مدار';
      await storedInvoice(client.id);
      await pumpApp(tester);

      await tester.tap(find.byType(InvoiceCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('اربط بعقد'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('عقد جديد'));
      await tester.pumpAndSettle();

      // The form opens filled from the invoice, and the title is still the
      // user's to change.
      await tester.enterText(find.byType(TextField).first, 'عقد تصميم هوية');
      await tester.tap(find.text('يتم الدفع خلال 15 يوم من تسليم العمل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ العقد'));
      await tester.pumpAndSettle();

      // Back on the invoice, the contract line already names the new contract.
      expect(find.text('تم ربط الفاتورة بالعقد'), findsOneWidget);
      expect(find.text('مفيش عقد مرتبط'), findsNothing);
      expect(find.textContaining('عقد تصميم هوية'), findsWidgets);

      // The contracts tab shows it without a manual reload.
      await tester.tap(find.byType(BackIconButton).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('العقود'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(ContractsView),
          matching: find.textContaining('عقد تصميم هوية'),
        ),
        findsWidgets,
      );
    },
  );
}
