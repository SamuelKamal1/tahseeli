import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/home/domain/repositories/payment_repository.dart';
import 'package:tahseeli/features/home/domain/repositories/settings_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/client.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/repositories/client_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/repositories/invoice_repository.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_draft.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_status.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_term.dart';
import 'package:tahseeli/features/contracts/domain/repositories/contract_repository.dart';

class InMemoryClientRepository implements ClientRepository {
  InMemoryClientRepository([List<Client> initial = const []])
    : _clients = [...initial];

  final List<Client> _clients;
  bool failOnAdd = false;
  bool failOnGetAll = false;
  int _nextId = 100;

  @override
  Future<List<Client>> getAll() async {
    if (failOnGetAll) throw StateError('load failed');
    return List.of(_clients);
  }

  @override
  Future<Client?> getById(int id) async {
    if (failOnGetAll) throw StateError('load failed');
    for (final client in _clients) {
      if (client.id == id) return client;
    }
    return null;
  }

  @override
  Future<Client> add({required String name, String? whatsapp}) async {
    if (failOnAdd) throw StateError('add failed');
    final client = Client(id: _nextId++, name: name, whatsapp: whatsapp);
    _clients.add(client);
    return client;
  }
}

class InMemoryInvoiceRepository implements InvoiceRepository {
  final Map<int, Invoice> items = {};
  bool failOnSave = false;
  bool failOnRemove = false;

  /// Above every stored id, so a seeded row is never overwritten.
  int get _nextId =>
      items.keys.fold<int>(0, (max, id) => id > max ? id : max) + 1;

  @override
  Future<Invoice> save(Invoice invoice) async {
    if (failOnSave) throw StateError('save failed');
    final stored = invoice.id == null ? invoice.copyWith(id: _nextId) : invoice;
    items[stored.id!] = stored;
    return stored;
  }

  @override
  Future<Invoice?> getById(int id) async => items[id];

  @override
  Future<void> remove(int id) async {
    if (failOnRemove) throw StateError('remove failed');
    items.remove(id);
  }

  @override
  Future<List<Invoice>> getAll() async => items.values.toList();
}

class InMemoryPaymentRepository implements PaymentRepository {
  final List<Payment> items = [];
  bool failOnAdd = false;

  /// Above every stored id, so a seeded row is never overwritten.
  int get _nextId =>
      items.fold<int>(
        0,
        (max, payment) => payment.id! > max ? payment.id! : max,
      ) +
      1;

  @override
  Future<Payment> add(Payment payment) async {
    if (failOnAdd) throw StateError('add failed');
    final stored = payment.copyWith(id: _nextId);
    items.add(stored);
    return stored;
  }

  @override
  Future<void> remove(int id) async {
    items.removeWhere((payment) => payment.id == id);
  }

  @override
  Future<List<Payment>> getAll() async => List.of(items);
}

class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

/// Contracts held in memory, with the same five suggested clauses the app seeds.
class InMemoryContractRepository implements ContractRepository {
  InMemoryContractRepository({
    List<Contract>? contracts,
    Map<int, String> clientNames = const {},
  }) : _contracts = [...?contracts],
       clientNames = {...clientNames};

  final List<Contract> _contracts;

  /// What each invoice id is called, so a linked row can name its invoice.
  final Map<int, String> invoiceTitles = {};

  /// What each client id is called in a contract row.
  final Map<int, String> clientNames;
  final List<ContractTerm> terms = [
    const ContractTerm(
      id: '1',
      textAr: 'يتم الدفع خلال 15 يوم من تسليم العمل',
      textEn: 'Payment is due within 15 days of delivery',
    ),
    const ContractTerm(
      id: '2',
      textAr: 'دفعة مقدمة 50% قبل بدء العمل',
      textEn: '50% is paid upfront before the work starts',
    ),
    const ContractTerm(
      id: '3',
      textAr: 'التعديلات تشمل 3 جولات، وأي تعديل إضافي بيتسعّر لوحده',
      textEn:
          'Revisions cover 3 rounds, and any extra round is priced on its own',
    ),
  ];

  bool failOnAdd = false;
  bool failOnRead = false;
  int _nextId = 100;

  List<Contract> get stored => List.unmodifiable(_contracts);

  @override
  Future<List<Contract>> getAll() async {
    if (failOnRead) throw Exception('read failed');
    return List.unmodifiable(_contracts);
  }

  @override
  Future<List<ContractTerm>> getTerms() async {
    if (failOnRead) throw Exception('read failed');
    return List.unmodifiable(terms);
  }

  @override
  Future<Contract> add(ContractDraft draft) async {
    if (failOnAdd) throw Exception('add failed');
    final contract = Contract(
      id: _nextId++,
      clientId: draft.clientId,
      clientName: clientNameOf(draft.clientId),
      title: draft.title,
      amountMinor: draft.amountMinor,
      currency: draft.currency,
      status: ContractStatus.draft,
      clauses: draft.clauses,
    );
    _contracts.insert(0, contract);
    return contract;
  }

  /// The contract only keeps the client id, so the tests say what name to show.
  String clientNameOf(int id) => clientNames[id] ?? 'عميل $id';

  @override
  Future<Contract?> getById(int id) async {
    for (final contract in _contracts) {
      if (contract.id == id) return contract;
    }
    return null;
  }

  @override
  Future<List<Contract>> getLinkableForClient(int clientId) async => [
    for (final contract in _contracts)
      if (contract.clientId == clientId && !contract.hasInvoice) contract,
  ];

  @override
  Future<Contract?> getForInvoice(int invoiceId) async {
    for (final contract in _contracts) {
      if (contract.invoiceId == invoiceId) return contract;
    }
    return null;
  }

  @override
  Future<void> link({required int contractId, required int invoiceId}) async {
    final index = _contracts.indexWhere((c) => c.id == contractId);
    if (index == -1) throw StateError('no such contract');
    if (_contracts[index].hasInvoice) {
      throw StateError('This contract already has an invoice');
    }
    if (_contracts.any((c) => c.invoiceId == invoiceId)) {
      throw StateError('This invoice already belongs to a contract');
    }
    final c = _contracts[index];
    _contracts[index] = Contract(
      id: c.id,
      clientId: c.clientId,
      clientName: c.clientName,
      title: c.title,
      amountMinor: c.amountMinor,
      currency: c.currency,
      status: c.status,
      clauses: c.clauses,
      invoiceId: invoiceId,
      invoiceTitle: invoiceTitles[invoiceId] ?? c.title,
    );
  }
}
