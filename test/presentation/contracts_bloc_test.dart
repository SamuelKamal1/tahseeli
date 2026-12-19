import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_draft.dart';
import 'package:tahseeli/features/contracts/domain/usecases/load_contract_terms.dart';
import 'package:tahseeli/features/contracts/domain/usecases/create_invoice_from_contract.dart';
import 'package:tahseeli/features/contracts/domain/usecases/load_contracts.dart';
import 'package:tahseeli/features/contracts/domain/usecases/save_contract.dart';
import 'package:tahseeli/features/contracts/presentation/bloc/contracts_bloc.dart';
import 'package:tahseeli/features/contracts/presentation/bloc/contracts_event.dart';
import 'package:tahseeli/features/contracts/presentation/bloc/contracts_feedback.dart';
import 'package:tahseeli/features/contracts/presentation/bloc/contracts_state.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/add_client.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/get_clients.dart';

import '../support/fake_repositories.dart';

void main() {
  late InMemoryClientRepository clients;
  late InMemoryContractRepository contracts;

  setUp(() async {
    clients = InMemoryClientRepository();
    contracts = InMemoryContractRepository();
    final client = await clients.add(name: 'شركة مدار');
    contracts.clientNames[client.id] = 'شركة مدار';
  });

  ContractsBloc build() => ContractsBloc(
    loadContracts: LoadContracts(contracts),
    loadTerms: LoadContractTerms(contracts),
    getClients: GetClients(clients),
    saveContract: SaveContract(contracts),
    addClient: AddClient(clients),
    createInvoiceFromContract: CreateInvoiceFromContract(
      contractRepository: contracts,
      invoiceRepository: InMemoryInvoiceRepository(),
    ),
  );

  ContractDraft draft({int clientId = 1}) => ContractDraft(
    clientId: clientId,
    title: 'تصميم هوية بصرية',
    amountMinor: 1200000,
    currency: Currency.egp,
    clauses: const [],
  );

  blocTest<ContractsBloc, ContractsState>(
    'loading brings the contracts, the clauses and the clients',
    build: build,
    act: (bloc) => bloc.add(const ContractsStarted()),
    expect: () => [
      isA<ContractsState>().having(
        (s) => s.status,
        'status',
        ContractsStatus.loading,
      ),
      isA<ContractsState>()
          .having((s) => s.status, 'status', ContractsStatus.ready)
          .having((s) => s.contracts, 'contracts', isEmpty)
          .having((s) => s.terms, 'terms', hasLength(3))
          .having((s) => s.clients, 'clients', hasLength(1)),
    ],
  );

  blocTest<ContractsBloc, ContractsState>(
    'a failed read says so instead of showing an empty list',
    build: () {
      contracts.failOnRead = true;
      return build();
    },
    act: (bloc) => bloc.add(const ContractsStarted()),
    expect: () => [
      isA<ContractsState>().having(
        (s) => s.status,
        'status',
        ContractsStatus.loading,
      ),
      isA<ContractsState>().having(
        (s) => s.status,
        'status',
        ContractsStatus.failed,
      ),
    ],
  );

  blocTest<ContractsBloc, ContractsState>(
    'saving a contract stores it, reloads the list and says it was saved',
    build: build,
    act: (bloc) => bloc.add(ContractsCreateSubmitted(draft())),
    expect: () => [
      isA<ContractsState>().having((s) => s.isSaving, 'isSaving', true),
      isA<ContractsState>()
          .having((s) => s.status, 'status', ContractsStatus.ready)
          .having((s) => s.contracts, 'contracts', hasLength(1))
          .having((s) => s.isSaving, 'isSaving', false)
          .having(
            (s) => s.feedback?.kind,
            'feedback',
            ContractsFeedbackKind.created,
          ),
    ],
    verify: (_) async => expect(contracts.stored, hasLength(1)),
  );

  blocTest<ContractsBloc, ContractsState>(
    'a save that fails keeps the list and says so',
    build: () {
      contracts.failOnAdd = true;
      return build();
    },
    act: (bloc) => bloc.add(ContractsCreateSubmitted(draft())),
    expect: () => [
      isA<ContractsState>().having((s) => s.isSaving, 'isSaving', true),
      isA<ContractsState>()
          .having((s) => s.contracts, 'contracts', isEmpty)
          .having((s) => s.isSaving, 'isSaving', false)
          .having(
            (s) => s.feedback?.kind,
            'feedback',
            ContractsFeedbackKind.createFailed,
          ),
    ],
  );

  blocTest<ContractsBloc, ContractsState>(
    'a client added from the form shows up in the picker',
    build: build,
    act: (bloc) =>
        bloc.add(const ContractsClientAddSubmitted(name: 'أحمد سامي')),
    expect: () => [
      isA<ContractsState>().having((s) => s.clients, 'clients', hasLength(2)),
    ],
  );
}
