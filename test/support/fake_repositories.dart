import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/home/domain/repositories/payment_repository.dart';
import 'package:tahseeli/features/home/domain/repositories/settings_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/client.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/repositories/client_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/repositories/invoice_repository.dart';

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
