import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/app/tahseeli_app.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/theme/app_theme.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/home/domain/entities/home_invoice.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/home/presentation/widgets/invoice_card.dart';
import 'package:tahseeli/features/invoice_detail/domain/entities/invoice_detail.dart';
import 'package:tahseeli/features/invoice_detail/domain/entities/payment_record.dart';
import 'package:tahseeli/features/invoice_detail/domain/mappers/invoice_detail_mapper.dart';
import 'package:tahseeli/features/invoice_detail/presentation/screens/invoice_detail_view.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/presentation/screens/invoice_form_page.dart';
import 'package:tahseeli/features/reminder/presentation/screens/reminder_screen.dart';
import 'package:tahseeli/features/invoice_detail/presentation/widgets/edit_icon_button.dart';
import 'package:tahseeli/features/invoice_detail/presentation/widgets/payment_row.dart';

import '../support/fake_repositories.dart';
import '../support/home_seed.dart';

void main() {
  final today = DateTime(2026, 11, 27);
  DateTime daysFromToday(int days) =>
      DateTime(today.year, today.month, today.day + days);

  InvoiceDetail overdueDetail() => InvoiceDetail(
    id: 1042,
    clientId: 1,
    clientName: 'شركة مدار',
    description: 'تطوير تطبيق',
    amountMinor: 1200000,
    currency: Currency.egp,
    dueDate: daysFromToday(-12),
    payments: [
      PaymentRecord(
        id: 1,
        amountMinor: 300000,
        paidOn: daysFromToday(-22),
        method: 'InstaPay',
      ),
      PaymentRecord(
        id: 2,
        amountMinor: 200000,
        paidOn: daysFromToday(-14),
        method: 'فودافون كاش',
      ),
    ],
  );

  group('InvoiceDetail', () {
    test('counts what was paid, what is left and how much that is', () {
      final detail = overdueDetail();
      expect(detail.paidMinor, 500000);
      expect(detail.remainingMinor, 700000);
      expect(detail.paidPercent, 42);
      expect(detail.isPaid, isFalse);
      expect(detail.initial, 'ش');
    });

    test('is overdue with the days counted from the due date', () {
      final detail = overdueDetail();
      expect(detail.statusOn(today), InvoiceStatus.overdue);
      expect(detail.daysOverdueOn(today), 12);
    });

    test('is due soon before the due date', () {
      final detail = InvoiceDetail(
        id: 1,
        clientId: 1,
        clientName: 'أحمد سامي',
        description: 'تصميم',
        amountMinor: 600000,
        currency: Currency.egp,
        dueDate: daysFromToday(3),
        payments: const [],
      );
      expect(detail.statusOn(today), InvoiceStatus.dueSoon);
      expect(detail.daysOverdueOn(today), 0);
      expect(detail.paidPercent, 0);
    });

    test('is paid once the payments cover the amount', () {
      final detail = InvoiceDetail(
        id: 1,
        clientId: 1,
        clientName: 'Yara Design',
        description: 'واجهة موقع',
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: daysFromToday(-9),
        payments: [
          PaymentRecord(amountMinor: 45000, paidOn: daysFromToday(-8)),
        ],
      );
      expect(detail.statusOn(today), InvoiceStatus.paid);
      expect(detail.isPaid, isTrue);
      expect(detail.remainingMinor, 0);
      expect(detail.paidPercent, 100);
      expect(detail.daysOverdueOn(today), 0);
    });
  });

  group('InvoiceDetailMapper', () {
    HomeInvoice invoice({int amountMinor = 1200000, int? paidMinor}) =>
        HomeInvoice(
          id: 1042,
          clientName: 'شركة مدار',
          description: 'تطوير تطبيق',
          amountMinor: amountMinor,
          currency: Currency.egp,
          dueDate: daysFromToday(-12),
          status: InvoiceStatus.overdue,
          recordedPaidMinor: paidMinor,
        );

    test('shows the payments newest first', () {
      final detail = InvoiceDetailMapper.fromHome(
        invoice(paidMinor: 500000),
        [
          Payment(
            id: 1,
            invoiceId: 1042,
            amountMinor: 300000,
            paidOn: daysFromToday(-22),
          ),
          Payment(
            id: 2,
            invoiceId: 1042,
            amountMinor: 200000,
            paidOn: daysFromToday(-14),
          ),
        ],
        today: today,
        clientId: 1,
      );
      expect(detail.payments.map((row) => row.id), [2, 1]);
      expect(detail.paidMinor, 500000);
    });

    test('keeps the recorded total when an invoice has no payment rows', () {
      final detail = InvoiceDetailMapper.fromHome(
        HomeInvoice(
          id: 7,
          clientName: 'نور ستوديو',
          description: 'لوجو',
          amountMinor: 300000,
          currency: Currency.egp,
          dueDate: daysFromToday(-30),
          status: InvoiceStatus.paid,
          paidOn: daysFromToday(-31),
        ),
        const [],
        today: today,
        clientId: 1,
      );
      expect(detail.payments, hasLength(1));
      expect(detail.payments.single.amountMinor, 300000);
      expect(detail.payments.single.paidOn, daysFromToday(-31));
      expect(detail.isPaid, isTrue);
    });
  });

  group('InvoiceDetailView', () {
    Future<void> pumpDetail(
      WidgetTester tester, {
      required InvoiceDetail detail,
      Locale locale = const Locale('ar'),
      VoidCallback? onRecordPayment,
      VoidCallback? onEdit,
      VoidCallback? onSendReminder,
      VoidCallback? onDelete,
    }) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: [
            AppStrings.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: InvoiceDetailView(
            detail: detail,
            today: today,
            onBack: () {},
            onEdit: onEdit,
            onRecordPayment: onRecordPayment,
            onSendReminder: onSendReminder,
            onDelete: onDelete,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the number, what is left, the payments and the client', (
      tester,
    ) async {
      await pumpDetail(tester, detail: overdueDetail(), onRecordPayment: () {});

      expect(find.textContaining('#1042'), findsOneWidget);
      expect(find.textContaining('تطوير تطبيق'), findsOneWidget);
      expect(find.text('متأخر 12 يوم'), findsOneWidget);
      expect(find.textContaining('المتبقي من أصل'), findsOneWidget);
      expect(find.textContaining('12,000 ج.م'), findsOneWidget);
      expect(find.text('7,000 ج.م'), findsOneWidget);
      expect(find.textContaining('اتدفع'), findsOneWidget);
      expect(find.textContaining('5,000 ج.م'), findsOneWidget);
      expect(find.textContaining('42%'), findsOneWidget);
      expect(find.byType(PaymentRow), findsNWidgets(2));
      expect(find.text('+3,000 ج.م'), findsOneWidget);
      expect(find.text('+2,000 ج.م'), findsOneWidget);
      expect(find.textContaining('دفعة · '), findsNWidgets(2));
      expect(find.textContaining('InstaPay'), findsOneWidget);
      expect(find.textContaining('شركة مدار'), findsOneWidget);
      expect(find.textContaining('تطوير تطبيق'), findsOneWidget);
      expect(find.textContaining('يستحق 15 نوف'), findsOneWidget);
      expect(find.text('تسجيل دفعة'), findsOneWidget);
    });

    testWidgets('leads with the number when there is no description', (
      tester,
    ) async {
      final detail = InvoiceDetail(
        id: 1043,
        clientId: 1,
        clientName: 'أحمد سامي',
        description: '   ',
        amountMinor: 600000,
        currency: Currency.egp,
        dueDate: daysFromToday(3),
        payments: const [],
      );
      await pumpDetail(tester, detail: detail, onRecordPayment: () {});

      final titles = find.textContaining('#1043');
      expect(titles, findsOneWidget);
      expect(tester.widget<Text>(titles).style?.fontSize, 20);
    });

    testWidgets('says so while nothing has been paid', (tester) async {
      final detail = InvoiceDetail(
        id: 1043,
        clientId: 1,
        clientName: 'أحمد سامي',
        description: 'تصميم هوية بصرية',
        amountMinor: 600000,
        currency: Currency.egp,
        dueDate: daysFromToday(3),
        payments: const [],
      );
      await pumpDetail(tester, detail: detail, onRecordPayment: () {});

      expect(find.text('لسه مفيش دفعات'), findsOneWidget);
      expect(find.byType(PaymentRow), findsNothing);
      expect(find.text('0%'), findsNothing);
      expect(find.textContaining('0%'), findsOneWidget);
    });

    testWidgets('hides the action on a settled invoice', (tester) async {
      final detail = InvoiceDetail(
        id: 1044,
        clientId: 1,
        clientName: 'Yara Design',
        description: 'واجهة موقع',
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: daysFromToday(-9),
        payments: [
          PaymentRecord(amountMinor: 45000, paidOn: daysFromToday(-8)),
        ],
      );
      await pumpDetail(tester, detail: detail);

      expect(find.text('مدفوعة بالكامل'), findsOneWidget);
      expect(find.textContaining('دُفع 19 نوف'), findsOneWidget);
      expect(find.textContaining('#1044'), findsOneWidget);
      expect(find.text('\$450'), findsOneWidget);
      expect(find.text('تسجيل دفعة'), findsNothing);
      expect(find.text('إرسال تذكير'), findsNothing);
      expect(find.byType(EditIconButton), findsNothing);
    });

    testWidgets('records a payment when the action is tapped', (tester) async {
      var tapped = 0;
      await pumpDetail(
        tester,
        detail: overdueDetail(),
        onRecordPayment: () => tapped++,
      );

      await tester.tap(find.text('تسجيل دفعة'));
      await tester.pumpAndSettle();
      expect(tapped, 1);
    });

    testWidgets('offers the delete action when there is one', (tester) async {
      var deletes = 0;
      await pumpDetail(
        tester,
        detail: overdueDetail(),
        onRecordPayment: () {},
        onDelete: () => deletes++,
      );

      expect(find.text('حذف الفاتورة'), findsOneWidget);
      await tester.tap(find.text('حذف الفاتورة'));
      await tester.pumpAndSettle();
      expect(deletes, 1);
    });

    testWidgets('hides the delete action when there is none', (tester) async {
      await pumpDetail(tester, detail: overdueDetail(), onRecordPayment: () {});
      expect(find.text('حذف الفاتورة'), findsNothing);
    });

    testWidgets('offers the edit action when there is one', (tester) async {
      var edits = 0;
      await pumpDetail(
        tester,
        detail: overdueDetail(),
        onRecordPayment: () {},
        onEdit: () => edits++,
      );

      expect(find.byType(EditIconButton), findsOneWidget);
      await tester.tap(find.byType(EditIconButton));
      await tester.pumpAndSettle();
      expect(edits, 1);
    });

    testWidgets('offers the reminder under the record action', (tester) async {
      var reminders = 0;
      await pumpDetail(
        tester,
        detail: overdueDetail(),
        onRecordPayment: () {},
        onSendReminder: () => reminders++,
      );

      expect(find.text('تسجيل دفعة'), findsOneWidget);
      expect(find.text('إرسال تذكير'), findsOneWidget);
      await tester.tap(find.text('إرسال تذكير'));
      await tester.pumpAndSettle();
      expect(reminders, 1);
    });

    testWidgets('keeps the edit action on a settled invoice', (tester) async {
      final detail = InvoiceDetail(
        id: 1044,
        clientId: 1,
        clientName: 'Yara Design',
        description: 'واجهة موقع',
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: daysFromToday(-9),
        payments: [
          PaymentRecord(amountMinor: 45000, paidOn: daysFromToday(-8)),
        ],
      );
      await pumpDetail(tester, detail: detail, onEdit: () {});

      expect(find.byType(EditIconButton), findsOneWidget);
      expect(find.text('تسجيل دفعة'), findsNothing);
    });

    testWidgets('writes the screen in English too', (tester) async {
      await pumpDetail(
        tester,
        detail: overdueDetail(),
        locale: const Locale('en'),
        onRecordPayment: () {},
      );

      expect(find.textContaining('#1042'), findsOneWidget);
      expect(find.textContaining('تطوير تطبيق'), findsOneWidget);
      expect(find.text('12 days overdue'), findsOneWidget);
      expect(find.textContaining('Remaining of'), findsOneWidget);
      expect(find.textContaining('EGP 12,000'), findsOneWidget);
      expect(find.text('EGP 7,000'), findsOneWidget);
      expect(find.textContaining('paid ('), findsOneWidget);
      expect(find.textContaining('Payment · '), findsNWidgets(2));
      expect(find.textContaining('InstaPay'), findsOneWidget);
      expect(find.text('Record payment'), findsOneWidget);
    });
  });

  testWidgets('tapping an invoice on Home opens its detail', (tester) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: dateOnly(DateTime.now()),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceDetailView), findsOneWidget);
  });

  testWidgets('records a payment from the detail and stays on the invoice', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: dateOnly(DateTime.now()),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    final before = (await payments.getAll()).length;

    await tester.tap(find.text('تسجيل دفعة'));
    await tester.pumpAndSettle();
    expect(find.text('تأكيد الدفع'), findsOneWidget);

    await tester.tap(find.text('تأكيد الدفع'));
    await tester.pumpAndSettle();

    // The screen stays on the invoice it changed, with the payment on it.
    expect(find.byType(InvoiceDetailView), findsOneWidget);
    expect(await payments.getAll(), hasLength(before + 1));
    expect(find.textContaining('تم تسجيل دفعة'), findsOneWidget);
    expect(find.text('تراجع'), findsOneWidget);
  });

  testWidgets('undoing a payment from the detail takes it out again', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: dateOnly(DateTime.now()),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    final before = (await payments.getAll()).length;

    await tester.tap(find.text('تسجيل دفعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد الدفع'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();

    expect(await payments.getAll(), hasLength(before));
    expect(find.byType(InvoiceDetailView), findsOneWidget);
  });

  testWidgets('editing from the detail opens the form on that invoice', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: dateOnly(DateTime.now()),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditIconButton));
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceFormPage), findsOneWidget);
    expect(find.text('Work'), findsWidgets);
  });

  testWidgets('the detail opens the reminder written from its invoice', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: dateOnly(DateTime.now()),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال تذكير'));
    await tester.pumpAndSettle();

    expect(find.byType(ReminderScreen), findsOneWidget);
    expect(find.textContaining('فاتورة'), findsWidgets);
    expect(find.textContaining('Work'), findsOneWidget);
  });

  testWidgets('hides the reminder when the client has no WhatsApp number', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    final client = await clients.add(name: 'أحمد سامي');
    final today = dateOnly(DateTime.now());
    await invoices.save(
      Invoice(
        clientId: client.id,
        amountMinor: 600000,
        currency: Currency.egp,
        description: 'تصميم',
        dueDate: today.add(const Duration(days: 3)),
        autoReminder: true,
        createdAt: today,
      ),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceDetailView), findsOneWidget);
    expect(find.text('تسجيل دفعة'), findsOneWidget);
    expect(find.text('إرسال تذكير'), findsNothing);
  });

  testWidgets('deleting an invoice with nothing paid returns to Home', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    final client = await clients.add(
      name: 'أحمد سامي',
      whatsapp: '+201000000001',
    );
    final today = dateOnly(DateTime.now());
    final stored = await invoices.save(
      Invoice(
        clientId: client.id,
        amountMinor: 600000,
        currency: Currency.egp,
        description: 'تصميم',
        dueDate: today.add(const Duration(days: 3)),
        autoReminder: true,
        createdAt: today,
      ),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الفاتورة'));
    await tester.pumpAndSettle();

    expect(find.text('حذف الفاتورة؟'), findsOneWidget);
    await tester.tap(find.text('احذف'));
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceDetailView), findsNothing);
    expect(find.text('تم حذف الفاتورة'), findsOneWidget);
    expect(invoices.items.containsKey(stored.id), isFalse);
  });

  testWidgets('an invoice that holds a payment says why it stays', (
    tester,
  ) async {
    final clients = InMemoryClientRepository();
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    final settings = InMemorySettingsRepository();
    final client = await clients.add(
      name: 'أحمد سامي',
      whatsapp: '+201000000001',
    );
    final today = dateOnly(DateTime.now());
    final stored = await invoices.save(
      Invoice(
        clientId: client.id,
        amountMinor: 600000,
        currency: Currency.egp,
        description: 'تصميم',
        dueDate: today.add(const Duration(days: 3)),
        autoReminder: true,
        createdAt: today,
      ),
    );
    await payments.add(
      Payment(invoiceId: stored.id!, amountMinor: 200000, paidOn: today),
    );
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

    await tester.tap(find.byType(InvoiceCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الفاتورة'));
    await tester.pumpAndSettle();

    expect(find.text('مش هينفع تتحذف'), findsOneWidget);
    await tester.tap(find.text('تمام'));
    await tester.pumpAndSettle();

    expect(find.byType(InvoiceDetailView), findsOneWidget);
    expect(invoices.items.containsKey(stored.id), isTrue);
  });
}
