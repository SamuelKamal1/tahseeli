import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/features/contracts/domain/usecases/link_contract_to_invoice.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/home/domain/usecases/record_payment.dart';
import 'package:tahseeli/features/home/domain/usecases/undo_payment.dart';
import 'package:tahseeli/features/invoice_detail/domain/usecases/delete_invoice.dart';
import 'package:tahseeli/features/invoice_detail/domain/usecases/load_invoice_detail.dart';
import 'package:tahseeli/features/invoice_detail/presentation/bloc/invoice_detail_bloc.dart';
import 'package:tahseeli/features/invoice_detail/presentation/bloc/invoice_detail_event.dart';
import 'package:tahseeli/features/invoice_detail/presentation/bloc/invoice_detail_feedback.dart';
import 'package:tahseeli/features/invoice_detail/presentation/bloc/invoice_detail_state.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

import '../support/fake_repositories.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;
  late InMemoryPaymentRepository payments;
  late InvoiceDetailBloc bloc;
  late DateTime today;

  setUp(() async {
    today = dateOnly(DateTime.now());
    clients = InMemoryClientRepository();
    invoices = InMemoryInvoiceRepository();
    payments = InMemoryPaymentRepository();
    final client = await clients.add(name: 'شركة مدار');
    invoices.items[1042] = Invoice(
      id: 1042,
      clientId: client.id,
      amountMinor: 1200000,
      currency: Currency.egp,
      description: 'تطوير تطبيق',
      dueDate: today.subtract(const Duration(days: 12)),
      autoReminder: true,
      createdAt: today,
    );
    await payments.add(
      Payment(
        invoiceId: 1042,
        amountMinor: 400000,
        paidOn: today.subtract(const Duration(days: 3)),
      ),
    );
    bloc = InvoiceDetailBloc(
      invoiceId: 1042,
      loadInvoiceDetail: LoadInvoiceDetail(
        invoiceRepository: invoices,
        contractRepository: InMemoryContractRepository(),
        clientRepository: clients,
        paymentRepository: payments,
      ),
      linkContractToInvoice: LinkContractToInvoice(
        InMemoryContractRepository(),
      ),
      recordPayment: RecordPayment(payments),
      undoPayment: UndoPayment(payments),
      deleteInvoice: DeleteInvoice(
        invoiceRepository: invoices,
        paymentRepository: payments,
      ),
      now: () => today,
    );
  });

  tearDown(() => bloc.close());

  Future<InvoiceDetailState> ready() async {
    bloc.add(const InvoiceDetailStarted());
    return bloc.stream.firstWhere(
      (state) => state.status == InvoiceDetailStatus.ready,
    );
  }

  test('loads the invoice, its client and its payments', () async {
    final state = await ready();

    expect(state.detail?.clientName, 'شركة مدار');
    expect(state.detail?.description, 'تطوير تطبيق');
    expect(state.detail?.amountMinor, 1200000);
    expect(state.detail?.paidMinor, 400000);
    expect(state.detail?.remainingMinor, 800000);
    expect(state.detail?.payments, hasLength(1));
    expect(state.today, today);
  });

  test('the first load shows loading, then the invoice', () async {
    final states = <InvoiceDetailStatus>[];
    final subscription = bloc.stream.listen(
      (state) => states.add(state.status),
    );
    addTearDown(subscription.cancel);

    await ready();

    expect(states.first, InvoiceDetailStatus.loading);
    expect(states.last, InvoiceDetailStatus.ready);
  });

  test('a read that fails ends in the failed state', () async {
    clients.failOnGetAll = true;

    bloc.add(const InvoiceDetailStarted());
    final failed = await bloc.stream.firstWhere(
      (state) => state.status == InvoiceDetailStatus.failed,
    );

    expect(failed.detail, isNull);
  });

  test(
    'an invoice that is no longer stored fails instead of showing empty',
    () async {
      final missing = InvoiceDetailBloc(
        invoiceId: 999,
        loadInvoiceDetail: LoadInvoiceDetail(
          invoiceRepository: invoices,
          contractRepository: InMemoryContractRepository(),
          clientRepository: clients,
          paymentRepository: payments,
        ),
        recordPayment: RecordPayment(payments),
        undoPayment: UndoPayment(payments),
        linkContractToInvoice: LinkContractToInvoice(
          InMemoryContractRepository(),
        ),
        deleteInvoice: DeleteInvoice(
          invoiceRepository: invoices,
          paymentRepository: payments,
        ),
        now: () => today,
      );
      addTearDown(missing.close);

      missing.add(const InvoiceDetailStarted());
      final failed = await missing.stream.firstWhere(
        (state) => state.status == InvoiceDetailStatus.failed,
      );

      expect(failed.detail, isNull);
    },
  );

  test(
    'recording a payment reloads the invoice and reports it with undo',
    () async {
      await ready();

      bloc.add(
        InvoiceDetailPaymentSubmitted(amountMinor: 300000, paidOn: today),
      );
      final state = await bloc.stream.firstWhere(
        (state) =>
            state.feedback?.kind == InvoiceDetailFeedbackKind.paymentRecorded,
      );

      expect(state.detail?.paidMinor, 700000);
      expect(state.detail?.remainingMinor, 500000);
      expect(state.detail?.payments, hasLength(2));
      expect(state.feedback?.amountMinor, 300000);
      expect(state.feedback?.currency, Currency.egp);
      expect(state.feedback?.paymentId, isNotNull);
      expect(await payments.getAll(), hasLength(2));
    },
  );

  test('undoing a payment takes it out and reloads', () async {
    final loaded = await ready();
    final paymentId = loaded.detail!.payments.single.id;

    bloc.add(InvoiceDetailPaymentUndoRequested(paymentId!));
    final state = await bloc.stream.firstWhere(
      (state) => state.detail?.payments.isEmpty ?? false,
    );

    expect(state.detail?.paidMinor, 0);
    expect(state.detail?.remainingMinor, 1200000);
    expect(await payments.getAll(), isEmpty);
  });

  test(
    'a payment that cannot be stored keeps the invoice and reports it',
    () async {
      final loaded = await ready();
      payments.failOnAdd = true;

      bloc.add(
        InvoiceDetailPaymentSubmitted(amountMinor: 300000, paidOn: today),
      );
      final state = await bloc.stream.firstWhere(
        (state) =>
            state.feedback?.kind == InvoiceDetailFeedbackKind.paymentFailed,
      );

      expect(state.detail?.paidMinor, loaded.detail?.paidMinor);
    },
  );

  test('a reload after an edit picks up the new amount', () async {
    await ready();
    final stored = invoices.items[1042]!;
    invoices.items[1042] = Invoice(
      id: stored.id,
      clientId: stored.clientId,
      amountMinor: 1500000,
      currency: stored.currency,
      description: stored.description,
      dueDate: stored.dueDate,
      autoReminder: stored.autoReminder,
      createdAt: stored.createdAt,
    );

    bloc.add(const InvoiceDetailReloadRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state.detail?.amountMinor == 1500000,
    );

    expect(state.status, InvoiceDetailStatus.ready);
    expect(state.detail?.remainingMinor, 1100000);
  });

  test('deleting an invoice with nothing paid removes it and closes', () async {
    await ready();
    // The seeded invoice has one payment; clear it first.
    for (final payment in await payments.getAll()) {
      await payments.remove(payment.id!);
    }

    bloc.add(const InvoiceDetailDeleteRequested());
    final state = await bloc.stream.firstWhere((state) => state.isDeleted);

    expect(state.isDeleted, isTrue);
    expect(invoices.items.containsKey(1042), isFalse);
  });

  test('an invoice that holds a payment is refused and stays', () async {
    await ready();

    bloc.add(const InvoiceDetailDeleteRequested());
    final state = await bloc.stream.firstWhere(
      (state) =>
          state.feedback?.kind == InvoiceDetailFeedbackKind.deleteRefused,
    );

    expect(state.isDeleted, isFalse);
    expect(invoices.items.containsKey(1042), isTrue);
  });

  test('a delete that fails says so and keeps the invoice', () async {
    await ready();
    for (final payment in await payments.getAll()) {
      await payments.remove(payment.id!);
    }
    invoices.failOnRemove = true;

    bloc.add(const InvoiceDetailDeleteRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == InvoiceDetailFeedbackKind.deleteFailed,
    );

    expect(state.isDeleted, isFalse);
    expect(invoices.items.containsKey(1042), isTrue);
  });
}
