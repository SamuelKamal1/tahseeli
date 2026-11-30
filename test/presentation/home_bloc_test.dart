import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/home/domain/entities/home_filter.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_sort.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';
import 'package:tahseeli/features/home/domain/usecases/load_home_data.dart';
import 'package:tahseeli/features/home/domain/usecases/record_payment.dart';
import 'package:tahseeli/features/home/domain/usecases/save_usd_rate.dart';
import 'package:tahseeli/features/home/domain/usecases/undo_payment.dart';
import 'package:tahseeli/features/home/presentation/bloc/home_bloc.dart';
import 'package:tahseeli/features/home/presentation/bloc/home_event.dart';
import 'package:tahseeli/features/home/presentation/bloc/home_feedback.dart';
import 'package:tahseeli/features/home/presentation/bloc/home_state.dart';

import '../support/fake_repositories.dart';
import '../support/home_seed.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;
  late InMemoryPaymentRepository payments;
  late InMemorySettingsRepository settings;
  late HomeBloc bloc;
  late DateTime today;

  setUp(() async {
    today = dateOnly(DateTime.now());
    clients = InMemoryClientRepository();
    invoices = InMemoryInvoiceRepository();
    payments = InMemoryPaymentRepository();
    settings = InMemorySettingsRepository();
    await seedHome(
      clients: clients,
      invoices: invoices,
      payments: payments,
      today: today,
    );
    bloc = HomeBloc(
      loadHomeData: LoadHomeData(
        invoiceRepository: invoices,
        clientRepository: clients,
        paymentRepository: payments,
        settingsRepository: settings,
      ),
      recordPayment: RecordPayment(payments),
      undoPayment: UndoPayment(payments),
      saveUsdRate: SaveUsdRate(settings),
      now: () => today,
    );
  });

  tearDown(() => bloc.close());

  Future<HomeState> ready() async {
    bloc.add(const HomeStarted());
    return bloc.stream.firstWhere((state) => state.status == HomeStatus.ready);
  }

  test('loads the stored invoices, their payments and the summary', () async {
    final state = await ready();

    expect(state.invoices, hasLength(8));
    expect(state.attentionCount, 4);
    expect(state.summary.dueSoonTotalMinor, 850000);
    expect(state.summary.dueSoonCount, 2);
    // 8,000 left on the partially paid invoice.
    expect(state.summary.overdueTotalMinor, 800000);
    expect(state.summary.overdueCount, 1);
    expect(state.summary.overdueUsdTotalMinor, 30000);
    // 4,000 partial + 9,750 + 12,000 collected this month.
    expect(state.summary.collectedThisMonthMinor, 2575000);
    expect(state.summary.collectedThisMonthUsdMinor, 45000);
    expect(state.summary.collectedChangePercent, 40);
  });

  test(
    'a partially paid invoice shows what is left and stays overdue',
    () async {
      final state = await ready();

      final row = state.invoices.firstWhere((invoice) => invoice.id == 2);
      expect(row.remainingMinor, 800000);
      expect(row.isPartiallyPaid, isTrue);
      expect(row.status, InvoiceStatus.overdue);
    },
  );

  test('recording the rest settles the invoice and reports it', () async {
    await ready();

    bloc.add(
      HomePaymentSubmitted(invoiceId: 2, amountMinor: 800000, paidOn: today),
    );
    final state = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == HomeFeedbackKind.paymentRecorded,
    );

    final row = state.invoices.firstWhere((invoice) => invoice.id == 2);
    expect(row.status, InvoiceStatus.paid);
    expect(row.paidOn, today);
    expect(state.summary.overdueTotalMinor, 0);
    expect(state.attentionCount, 3);
    expect(state.feedback?.amountMinor, 800000);
    expect(state.feedback?.currency, Currency.egp);
    expect(state.feedback?.paymentId, isNotNull);
    expect(payments.items, hasLength(6));
  });

  test('undo takes the payment back out', () async {
    await ready();
    bloc.add(
      HomePaymentSubmitted(invoiceId: 2, amountMinor: 800000, paidOn: today),
    );
    final recorded = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == HomeFeedbackKind.paymentRecorded,
    );

    bloc.add(HomePaymentUndoRequested(recorded.feedback!.paymentId!));
    final state = await bloc.stream.firstWhere(
      (state) =>
          state.feedback?.kind == HomeFeedbackKind.paymentRecorded &&
          state.invoices.firstWhere((invoice) => invoice.id == 2).status ==
              InvoiceStatus.overdue,
    );

    expect(payments.items, hasLength(5));
    expect(state.summary.overdueTotalMinor, 800000);
  });

  test('a failed payment is reported and changes nothing', () async {
    await ready();
    payments.failOnAdd = true;

    bloc.add(
      HomePaymentSubmitted(invoiceId: 2, amountMinor: 800000, paidOn: today),
    );
    final state = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == HomeFeedbackKind.paymentFailed,
    );

    expect(state.summary.overdueTotalMinor, 800000);
  });

  test('the rate is stored, read back and cleared', () async {
    await ready();
    expect(bloc.state.egpPerUsd, isNull);

    bloc.add(const HomeRateSubmitted(48.5));
    final saved = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == HomeFeedbackKind.rateSaved,
    );
    expect(saved.egpPerUsd, 48.5);
    expect(settings.values['usd_rate'], '48.5');

    bloc.add(const HomeRateSubmitted(null));
    final cleared = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == HomeFeedbackKind.rateRemoved,
    );
    expect(cleared.egpPerUsd, isNull);
    expect(settings.values.containsKey('usd_rate'), isFalse);
  });

  test('filters and sorts the rows', () async {
    await ready();

    bloc.add(const HomeFilterChanged(HomeFilter.overdue));
    final overdue = await bloc.stream.firstWhere(
      (state) => state.filter == HomeFilter.overdue,
    );
    expect(overdue.visibleInvoices, hasLength(2));
    expect(
      overdue.visibleInvoices.every(
        (invoice) => invoice.status == InvoiceStatus.overdue,
      ),
      isTrue,
    );

    bloc.add(const HomeSortChanged(InvoiceSort.clientName));
    final sorted = await bloc.stream.firstWhere(
      (state) => state.sort == InvoiceSort.clientName,
    );
    expect(sorted.visibleInvoices, hasLength(2));
  });
}
