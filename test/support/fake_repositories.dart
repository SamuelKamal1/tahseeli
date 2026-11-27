import 'package:tahseeli/features/invoice_form/domain/entities/client.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/repositories/client_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/repositories/invoice_repository.dart';

class InMemoryClientRepository implements ClientRepository {
  InMemoryClientRepository([List<Client> initial = const []])
    : _clients = [...initial];

  final List<Client> _clients;
  bool failOnAdd = false;
  int _nextId = 100;

  @override
  Future<List<Client>> getAll() async => List.of(_clients);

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
  int _nextId = 1;

  @override
  Future<Invoice> save(Invoice invoice) async {
    if (failOnSave) throw StateError('save failed');
    final stored = invoice.id == null
        ? invoice.copyWith(id: _nextId++)
        : invoice;
    items[stored.id!] = stored;
    return stored;
  }

  @override
  Future<Invoice?> getById(int id) async => items[id];
}
