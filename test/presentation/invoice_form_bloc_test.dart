import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/client.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/currency.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/add_client.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/get_clients.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/get_invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/save_invoice.dart';
import 'package:tahseeli/features/invoice_form/presentation/bloc/invoice_form_bloc.dart';

import '../support/fake_repositories.dart';

const sara = Client(id: 1, name: 'Sara');
final fixedNow = DateTime(2026, 11, 27, 18, 30);

void main() {
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;

  setUp(() {
    clients = InMemoryClientRepository([sara]);
    invoices = InMemoryInvoiceRepository();
  });

  InvoiceFormBloc build() => InvoiceFormBloc(
    getClients: GetClients(clients),
    addClient: AddClient(clients),
    getInvoice: GetInvoice(invoices),
    saveInvoice: SaveInvoice(invoices),
    now: () => fixedNow,
  );

  Future<InvoiceFormBloc> started() async {
    final bloc = build()..add(const InvoiceFormStarted());
    await bloc.stream.firstWhere((s) => s.status == InvoiceFormStatus.ready);
    return bloc;
  }

  test('default due date is 7 days from today, date only', () {
    expect(build().state.dueDate, DateTime(2026, 12, 4));
  });

  group('start', () {
    test('loads clients and becomes ready', () async {
      final bloc = await started();
      expect(bloc.state.clients, [sara]);
      expect(bloc.state.isEditing, isFalse);
      await bloc.close();
    });

    test('edit mode fills the form from the stored invoice', () async {
      final stored = await invoices.save(
        Invoice(
          clientId: 1,
          amountMinor: 125050,
          currency: Currency.usd,
          description: 'Logo',
          dueDate: DateTime(2026, 12, 20),
          autoReminder: false,
          createdAt: DateTime(2026, 11, 1),
        ),
      );
      final bloc = build()..add(InvoiceFormStarted(invoiceId: stored.id));
      final state = await bloc.stream.firstWhere(
        (s) => s.status == InvoiceFormStatus.ready,
      );
      expect(state.isEditing, isTrue);
      expect(state.selectedClient, sara);
      expect(state.amountText, '1250.50');
      expect(state.currency, Currency.usd);
      expect(state.description, 'Logo');
      expect(state.dueDate, DateTime(2026, 12, 20));
      expect(state.autoReminder, isFalse);
      await bloc.close();
    });

    test('unknown invoice id ends in loadFailed', () async {
      final bloc = build()..add(const InvoiceFormStarted(invoiceId: 999));
      final state = await bloc.stream.firstWhere(
        (s) => s.status != InvoiceFormStatus.loading,
      );
      expect(state.status, InvoiceFormStatus.loadFailed);
      await bloc.close();
    });
  });

  group('submit', () {
    test('invalid form shows errors and saves nothing', () async {
      final bloc = await started();
      bloc.add(const InvoiceFormSubmitted());
      final state = await bloc.stream.firstWhere((s) => s.showErrors);
      expect(state.visibleErrors.client, isNotNull);
      expect(state.visibleErrors.amount, isNotNull);
      expect(invoices.items, isEmpty);
      await bloc.close();
    });

    test('errors stay hidden until the first submit', () async {
      final bloc = await started();
      expect(bloc.state.visibleErrors.hasAny, isFalse);
      expect(bloc.state.errors.hasAny, isTrue);
      await bloc.close();
    });

    test(
      'valid form is saved with minor units and trimmed description',
      () async {
        final bloc = await started();
        bloc
          ..add(const InvoiceFormClientSelected(sara))
          ..add(const InvoiceFormAmountChanged('1250.5'))
          ..add(const InvoiceFormCurrencyChanged(Currency.usd))
          ..add(const InvoiceFormDescriptionChanged('  Logo  '))
          ..add(InvoiceFormDueDateChanged(DateTime(2026, 12, 15, 9, 30)))
          ..add(const InvoiceFormAutoReminderChanged(enabled: false))
          ..add(const InvoiceFormSubmitted());
        final state = await bloc.stream.firstWhere(
          (s) => s.status == InvoiceFormStatus.saved,
        );
        final saved = state.savedInvoice!;
        expect(saved.id, isNotNull);
        expect(saved.clientId, 1);
        expect(saved.amountMinor, 125050);
        expect(saved.currency, Currency.usd);
        expect(saved.description, 'Logo');
        expect(saved.dueDate, DateTime(2026, 12, 15));
        expect(saved.autoReminder, isFalse);
        expect(saved.createdAt, fixedNow);
        expect(invoices.items[saved.id], saved);
        await bloc.close();
      },
    );

    test('storage failure ends in saveFailed and keeps the input', () async {
      invoices.failOnSave = true;
      final bloc = await started();
      bloc
        ..add(const InvoiceFormClientSelected(sara))
        ..add(const InvoiceFormAmountChanged('10'))
        ..add(const InvoiceFormSubmitted());
      final state = await bloc.stream.firstWhere(
        (s) => s.status == InvoiceFormStatus.saveFailed,
      );
      expect(state.amountText, '10');
      expect(state.selectedClient, sara);
      await bloc.close();
    });

    test('editing keeps id and createdAt and updates the row', () async {
      final stored = await invoices.save(
        Invoice(
          clientId: 1,
          amountMinor: 1000,
          currency: Currency.egp,
          description: '',
          dueDate: DateTime(2026, 12, 20),
          autoReminder: true,
          createdAt: DateTime(2026, 11, 1),
        ),
      );
      final bloc = build()..add(InvoiceFormStarted(invoiceId: stored.id));
      await bloc.stream.firstWhere((s) => s.status == InvoiceFormStatus.ready);
      bloc
        ..add(const InvoiceFormAmountChanged('20'))
        ..add(const InvoiceFormSubmitted());
      final state = await bloc.stream.firstWhere(
        (s) => s.status == InvoiceFormStatus.saved,
      );
      expect(state.savedInvoice!.id, stored.id);
      expect(state.savedInvoice!.createdAt, DateTime(2026, 11, 1));
      expect(invoices.items, hasLength(1));
      expect(invoices.items[stored.id]!.amountMinor, 2000);
      await bloc.close();
    });
  });

  group('clients', () {
    test('adding a client selects it', () async {
      final bloc = await started();
      bloc.add(
        const InvoiceFormClientAdded(name: 'Adam', whatsapp: '+201000000001'),
      );
      final state = await bloc.stream.firstWhere(
        (s) => s.selectedClient?.name == 'Adam',
      );
      expect(state.clients.map((c) => c.name), ['Adam', 'Sara']);
      await bloc.close();
    });

    test('failing to add reports clientAddFailed', () async {
      clients.failOnAdd = true;
      final bloc = await started();
      bloc.add(const InvoiceFormClientAdded(name: 'Adam'));
      final state = await bloc.stream.firstWhere(
        (s) => s.status == InvoiceFormStatus.clientAddFailed,
      );
      expect(state.selectedClient, isNull);
      await bloc.close();
    });
  });

  blocTest<InvoiceFormBloc, InvoiceFormState>(
    'reset clears the form but keeps clients',
    build: build,
    seed: () => InvoiceFormState(
      status: InvoiceFormStatus.saved,
      clients: const [sara],
      selectedClient: sara,
      amountText: '5',
      dueDate: DateTime(2026, 12, 1),
      formVersion: 3,
    ),
    act: (bloc) => bloc.add(const InvoiceFormReset()),
    expect: () => [
      InvoiceFormState(
        status: InvoiceFormStatus.ready,
        clients: const [sara],
        dueDate: DateTime(2026, 12, 4),
        formVersion: 4,
      ),
    ],
  );
}
