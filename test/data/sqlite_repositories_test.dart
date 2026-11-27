import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tahseeli/core/database/app_database.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_client_repository.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_invoice_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/currency.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late SqliteClientRepository clients;
  late SqliteInvoiceRepository invoices;

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    clients = SqliteClientRepository(db);
    invoices = SqliteInvoiceRepository(db);
  });

  tearDown(() => db.close());

  Invoice sample(int clientId) => Invoice(
    clientId: clientId,
    amountMinor: 125050,
    currency: Currency.usd,
    description: 'Logo',
    dueDate: DateTime(2026, 12, 15),
    autoReminder: false,
    createdAt: DateTime(2026, 11, 27, 18, 30),
  );

  test('clients are stored and listed by name, case-insensitive', () async {
    await clients.add(name: 'sara', whatsapp: '+201000000001');
    await clients.add(name: 'Adam');
    final all = await clients.getAll();
    expect(all.map((c) => c.name), ['Adam', 'sara']);
    expect(all.last.whatsapp, '+201000000001');
    expect(all.first.whatsapp, isNull);
  });

  test('an invoice round-trips through the database', () async {
    final client = await clients.add(name: 'Sara');
    final saved = await invoices.save(sample(client.id));
    expect(saved.id, isNotNull);
    expect(await invoices.getById(saved.id!), saved);
  });

  test('saving with an id updates the same row', () async {
    final client = await clients.add(name: 'Sara');
    final saved = await invoices.save(sample(client.id));
    final changed = Invoice(
      id: saved.id,
      clientId: saved.clientId,
      amountMinor: 999,
      currency: Currency.egp,
      description: 'Changed',
      dueDate: DateTime(2027, 1, 2),
      autoReminder: true,
      createdAt: saved.createdAt,
    );
    await invoices.save(changed);
    expect(await invoices.getById(saved.id!), changed);
    expect(await db.query('invoices'), hasLength(1));
  });

  test('updating a missing invoice throws', () {
    expect(() => invoices.save(sample(1).copyWith(id: 42)), throwsStateError);
  });

  test('unknown id returns null', () async {
    expect(await invoices.getById(7), isNull);
  });

  test('an invoice needs an existing client', () {
    expect(() => invoices.save(sample(999)), throwsA(isA<DatabaseException>()));
  });
}
