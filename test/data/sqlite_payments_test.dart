import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tahseeli/core/database/app_database.dart';
import 'package:tahseeli/features/home/data/repositories/sqlite_payment_repository.dart';
import 'package:tahseeli/features/home/data/repositories/sqlite_settings_repository.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_client_repository.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_invoice_repository.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late SqlitePaymentRepository payments;
  late SqliteSettingsRepository settings;
  late SqliteInvoiceRepository invoices;
  late SqliteClientRepository clients;

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    payments = SqlitePaymentRepository(db);
    settings = SqliteSettingsRepository(db);
    invoices = SqliteInvoiceRepository(db);
    clients = SqliteClientRepository(db);
  });

  tearDown(() => db.close());

  Future<int> storedInvoice() async {
    final client = await clients.add(name: 'Sara');
    final invoice = await invoices.save(
      Invoice(
        clientId: client.id,
        amountMinor: 1200000,
        currency: Currency.egp,
        description: 'App',
        dueDate: DateTime(2026, 12, 15),
        autoReminder: true,
        createdAt: DateTime(2026, 11, 27),
      ),
    );
    return invoice.id!;
  }

  test(
    'the database is at the current version with payments and settings',
    () async {
      final version = await db.getVersion();
      expect(version, AppDatabase.version);
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final names = tables.map((row) => row['name']).toList();
      expect(names, containsAll(['payments', 'settings']));
    },
  );

  test('payments are stored, listed oldest first and removed', () async {
    final invoiceId = await storedInvoice();

    final first = await payments.add(
      Payment(
        invoiceId: invoiceId,
        amountMinor: 400000,
        paidOn: DateTime(2026, 11, 20),
      ),
    );
    await payments.add(
      Payment(
        invoiceId: invoiceId,
        amountMinor: 800000,
        paidOn: DateTime(2026, 11, 25),
      ),
    );

    final all = await payments.getAll();
    expect(all.map((payment) => payment.amountMinor), [400000, 800000]);
    expect(all.first.id, first.id);

    await payments.remove(first.id!);
    expect((await payments.getAll()).map((p) => p.amountMinor), [800000]);
  });

  test('invoices can be listed, so Home can read them all', () async {
    await storedInvoice();
    await storedInvoice();
    expect(await invoices.getAll(), hasLength(2));
  });

  test('a setting is written, replaced, read and removed', () async {
    expect(await settings.read('usd_rate'), isNull);

    await settings.write('usd_rate', '48.5');
    expect(await settings.read('usd_rate'), '48.5');

    await settings.write('usd_rate', '50');
    expect(await settings.read('usd_rate'), '50');

    await settings.remove('usd_rate');
    expect(await settings.read('usd_rate'), isNull);
  });
}
