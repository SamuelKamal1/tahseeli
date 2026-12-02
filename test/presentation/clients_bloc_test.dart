import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/clients/domain/entities/client_summary.dart';
import 'package:tahseeli/features/clients/domain/usecases/load_clients.dart';
import 'package:tahseeli/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:tahseeli/features/clients/presentation/bloc/clients_event.dart';
import 'package:tahseeli/features/clients/presentation/bloc/clients_feedback.dart';
import 'package:tahseeli/features/clients/presentation/bloc/clients_state.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/add_client.dart';

import '../support/fake_repositories.dart';

void main() {
  final today = DateTime(2026, 12, 2);
  late InMemoryClientRepository clients;
  late InMemoryInvoiceRepository invoices;
  late InMemoryPaymentRepository payments;

  Invoice invoice({
    required int id,
    required int clientId,
    required int amountMinor,
    Currency currency = Currency.egp,
    required DateTime dueDate,
  }) {
    return Invoice(
      id: id,
      clientId: clientId,
      amountMinor: amountMinor,
      currency: currency,
      description: 'Work',
      dueDate: dueDate,
      autoReminder: true,
      createdAt: today,
    );
  }

  setUp(() async {
    clients = InMemoryClientRepository();
    invoices = InMemoryInvoiceRepository();
    payments = InMemoryPaymentRepository();

    final ahmed = (await clients.add(name: 'أحمد سامي')).id;
    final madar = (await clients.add(name: 'شركة مدار')).id;
    final sarah = (await clients.add(name: 'Sarah M.')).id;

    invoices.items
      ..[1] = invoice(
        id: 1,
        clientId: ahmed,
        amountMinor: 600000,
        dueDate: today.add(const Duration(days: 3)),
      )
      ..[2] = invoice(
        id: 2,
        clientId: madar,
        amountMinor: 1200000,
        dueDate: today.subtract(const Duration(days: 14)),
      )
      ..[3] = invoice(
        id: 3,
        clientId: sarah,
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: today.subtract(const Duration(days: 9)),
      );
    await payments.add(
      Payment(invoiceId: 2, amountMinor: 400000, paidOn: today),
    );
    await payments.add(
      Payment(invoiceId: 3, amountMinor: 45000, paidOn: today),
    );
  });

  ClientsBloc build() {
    return ClientsBloc(
      loadClients: LoadClients(
        clientRepository: clients,
        invoiceRepository: invoices,
        paymentRepository: payments,
      ),
      addClient: AddClient(clients),
      now: () => today,
    );
  }

  blocTest<ClientsBloc, ClientsState>(
    'the first load shows the spinner then the clients with their dues',
    build: build,
    act: (bloc) => bloc.add(const ClientsStarted()),
    expect: () => [
      isA<ClientsState>().having(
        (state) => state.status,
        'status',
        ClientsStatus.loading,
      ),
      isA<ClientsState>()
          .having((state) => state.status, 'status', ClientsStatus.ready)
          .having((state) => state.clientCount, 'clientCount', 3)
          .having(
            (state) => state.outstandingEgpMinor,
            'outstandingEgpMinor',
            1400000,
          ),
    ],
  );

  test('a failed read ends in the failed state', () async {
    clients.failOnGetAll = true;
    final bloc = build();
    bloc.add(const ClientsStarted());
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.status, ClientsStatus.failed);
    await bloc.close();
  });

  blocTest<ClientsBloc, ClientsState>(
    'the search keeps the matching client and the count stays whole',
    build: build,
    seed: () => const ClientsState(
      status: ClientsStatus.ready,
      clients: [
        ClientSummary(
          id: 1,
          name: 'أحمد سامي',
          openInvoiceCount: 1,
          hasOverdue: false,
          outstandingEgpMinor: 600000,
        ),
        ClientSummary(
          id: 2,
          name: 'شركة مدار',
          openInvoiceCount: 1,
          hasOverdue: true,
          outstandingEgpMinor: 800000,
        ),
      ],
    ),
    act: (bloc) => bloc.add(const ClientsQueryChanged('مدار')),
    expect: () => [
      isA<ClientsState>()
          .having((state) => state.isSearching, 'isSearching', isTrue)
          .having(
            (state) => state.visibleClients.single.name,
            'visible',
            'شركة مدار',
          )
          .having((state) => state.clientCount, 'clientCount', 2),
    ],
  );

  blocTest<ClientsBloc, ClientsState>(
    'a query of only marks counts as no search',
    build: build,
    seed: () => const ClientsState(
      status: ClientsStatus.ready,
      clients: [
        ClientSummary(
          id: 1,
          name: 'أحمد سامي',
          openInvoiceCount: 1,
          hasOverdue: false,
          outstandingEgpMinor: 600000,
        ),
      ],
    ),
    act: (bloc) => bloc.add(const ClientsQueryChanged('ً ')),
    expect: () => [
      isA<ClientsState>()
          .having((state) => state.isSearching, 'isSearching', isFalse)
          .having((state) => state.visibleClients, 'visible', hasLength(1)),
    ],
  );

  blocTest<ClientsBloc, ClientsState>(
    'adding a client stores it, reloads and reports it',
    build: build,
    act: (bloc) async {
      bloc.add(const ClientsStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ClientsAddSubmitted('منى حسن'));
    },
    expect: () => [
      isA<ClientsState>().having(
        (state) => state.status,
        'status',
        ClientsStatus.loading,
      ),
      isA<ClientsState>().having((state) => state.clientCount, 'count', 3),
      isA<ClientsState>()
          .having((state) => state.clientCount, 'count', 4)
          .having(
            (state) => state.feedback?.kind,
            'feedback',
            ClientsFeedbackKind.clientAdded,
          )
          .having(
            (state) => state.clients.last.hasOutstanding,
            'new client owes nothing',
            isFalse,
          ),
    ],
    verify: (_) async {
      final stored = await clients.getAll();
      expect(stored, hasLength(4));
      expect(stored.last.name, 'منى حسن');
    },
  );

  blocTest<ClientsBloc, ClientsState>(
    'a failed add keeps the rows and reports the failure',
    build: build,
    act: (bloc) async {
      bloc.add(const ClientsStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ClientsAddSubmitted('منى حسن'));
    },
    setUp: () => clients.failOnAdd = true,
    expect: () => [
      isA<ClientsState>().having(
        (state) => state.status,
        'status',
        ClientsStatus.loading,
      ),
      isA<ClientsState>().having((state) => state.clientCount, 'count', 3),
      isA<ClientsState>()
          .having((state) => state.clientCount, 'count', 3)
          .having(
            (state) => state.feedback?.kind,
            'feedback',
            ClientsFeedbackKind.addFailed,
          ),
    ],
  );

  blocTest<ClientsBloc, ClientsState>(
    'coming back to the tab picks up a new invoice',
    build: build,
    act: (bloc) async {
      bloc.add(const ClientsStarted());
      await Future<void>.delayed(Duration.zero);
      invoices.items[4] = invoice(
        id: 4,
        clientId: 100,
        amountMinor: 500000,
        dueDate: today.add(const Duration(days: 5)),
      );
      bloc.add(const ClientsReloadRequested());
    },
    wait: const Duration(milliseconds: 20),
    skip: 2,
    expect: () => [
      isA<ClientsState>().having(
        (state) => state.outstandingEgpMinor,
        'outstandingEgpMinor',
        1900000,
      ),
    ],
  );
}
