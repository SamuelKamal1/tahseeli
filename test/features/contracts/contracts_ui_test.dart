import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_draft.dart';
import 'package:tahseeli/features/contracts/presentation/widgets/contract_row.dart';

import '../../support/fake_repositories.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryContractRepository contracts;

  setUp(() {
    clients = InMemoryClientRepository();
    contracts = InMemoryContractRepository();
  });

  Future<void> openContracts(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TahseeliApp(
        clientRepository: clients,
        invoiceRepository: InMemoryInvoiceRepository(),
        paymentRepository: InMemoryPaymentRepository(),
        settingsRepository: InMemorySettingsRepository(),
        contractRepository: contracts,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('العقود'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the stored contracts with their client and amount', (
    tester,
  ) async {
    final client = await clients.add(name: 'شركة مدار');
    contracts.clientNames[client.id] = 'شركة مدار';
    await contracts.add(
      ContractDraft(
        clientId: client.id,
        title: 'تصميم هوية بصرية',
        amountMinor: 1200000,
        currency: Currency.egp,
        clauses: const [],
      ),
    );
    await openContracts(tester);

    expect(find.byType(ContractRow), findsOneWidget);
    expect(find.textContaining('تصميم هوية بصرية'), findsOneWidget);
    expect(find.textContaining('شركة مدار'), findsOneWidget);
    expect(find.text('12,000 ج.م'), findsOneWidget);
    expect(find.text('مسودة'), findsOneWidget);
  });

  testWidgets('says so while there are no contracts', (tester) async {
    await openContracts(tester);

    expect(find.byType(ContractRow), findsNothing);
    expect(find.text('مفيش عقود لسه'), findsOneWidget);
  });

  testWidgets('saving the form stores the contract and shows it', (
    tester,
  ) async {
    await clients.add(name: 'شركة مدار');
    await openContracts(tester);

    await tester.tap(find.byTooltip('عقد جديد'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('اختار عميل أو ضيف جديد...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('شركة مدار').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'تصميم هوية بصرية');
    await tester.enterText(find.byType(TextField).at(1), '12000');
    await tester.tap(find.text('يتم الدفع خلال 15 يوم من تسليم العمل'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('حفظ العقد'));
    await tester.pumpAndSettle();

    expect(contracts.stored, hasLength(1));
    expect(contracts.stored.single.amountMinor, 1200000);
    expect(contracts.stored.single.clauses, hasLength(1));
    expect(find.byType(ContractRow), findsOneWidget);
    expect(find.text('تم حفظ العقد'), findsOneWidget);
  });

  testWidgets('the form counts the picked clauses and stays disabled until it '
      'is complete', (tester) async {
    await openContracts(tester);
    await tester.tap(find.byTooltip('عقد جديد'));
    await tester.pumpAndSettle();

    expect(find.text('مفيش شروط مختارة'), findsOneWidget);
    await tester.tap(find.text('يتم الدفع خلال 15 يوم من تسليم العمل'));
    await tester.pumpAndSettle();
    expect(find.text('شرط واحد مختار'), findsOneWidget);

    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'حفظ العقد'),
    );
    expect(save.onPressed, isNull);
  });
}
