import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tahseeli/core/database/app_database.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/contracts/data/repositories/sqlite_contract_repository.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_draft.dart';
import 'package:tahseeli/features/contracts/domain/usecases/create_invoice_from_contract.dart';
import 'package:tahseeli/features/contracts/domain/usecases/link_contract_to_invoice.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_client_repository.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_invoice_repository.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late SqliteContractRepository contracts;
  late SqliteInvoiceRepository invoices;
  late SqliteClientRepository clients;
  final today = DateTime(2026, 12, 19);

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    contracts = SqliteContractRepository(db);
    invoices = SqliteInvoiceRepository(db);
    clients = SqliteClientRepository(db);
  });

  tearDown(() => db.close());

  Future<int> storedContract({String title = 'تصميم هوية بصرية'}) async {
    final client = await clients.add(name: 'شركة مدار');
    final contract = await contracts.add(
      ContractDraft(
        clientId: client.id,
        title: title,
        amountMinor: 1200000,
        currency: Currency.egp,
        clauses: const [],
      ),
    );
    return contract.id;
  }

  Future<int> storedInvoice(int clientId, {int amountMinor = 1200000}) async {
    final invoice = await invoices.save(
      Invoice(
        clientId: clientId,
        amountMinor: amountMinor,
        currency: Currency.egp,
        description: 'تطوير تطبيق',
        dueDate: today,
        autoReminder: true,
        createdAt: today,
      ),
    );
    return invoice.id!;
  }

  test('a contract turns into one invoice that carries its facts', () async {
    final contractId = await storedContract();
    final contract = (await contracts.getById(contractId))!;

    final invoice = await CreateInvoiceFromContract(
      contractRepository: contracts,
      invoiceRepository: invoices,
    )(contractId, today: today, dueDate: today);

    expect(invoice.clientId, contract.clientId);
    expect(invoice.amountMinor, 1200000);
    expect(invoice.currency, Currency.egp);
    expect(invoice.description, 'تصميم هوية بصرية');
    expect(invoice.dueDate, today);

    final linked = (await contracts.getById(contractId))!;
    expect(linked.invoiceId, invoice.id);
    expect((await contracts.getForInvoice(invoice.id!))?.id, contractId);
  });

  test('a contract that already has an invoice refuses a second one', () async {
    final contractId = await storedContract();
    final useCase = CreateInvoiceFromContract(
      contractRepository: contracts,
      invoiceRepository: invoices,
    );
    await useCase(contractId, today: today, dueDate: today);

    await expectLater(
      useCase(contractId, today: today, dueDate: today),
      throwsStateError,
    );
    expect(await invoices.getAll(), hasLength(1));
  });

  test(
    'an invoice that already belongs to a contract refuses a second link',
    () async {
      final first = await storedContract(title: 'أول عقد');
      final second = await storedContract(title: 'تاني عقد');
      final contract = (await contracts.getById(first))!;
      final invoiceId = await storedInvoice(contract.clientId);
      await LinkContractToInvoice(contracts)(
        contractId: first,
        invoiceId: invoiceId,
      );

      await expectLater(
        LinkContractToInvoice(contracts)(
          contractId: second,
          invoiceId: invoiceId,
        ),
        throwsStateError,
      );
      expect((await contracts.getForInvoice(invoiceId))?.id, first);
    },
  );

  test(
    'the picker offers only the same client\'s contracts with no invoice',
    () async {
      final client = await clients.add(name: 'شركة مدار');
      final other = await clients.add(name: 'أحمد سامي');
      final free = await contracts.add(
        ContractDraft(
          clientId: client.id,
          title: 'حر',
          amountMinor: 100000,
          currency: Currency.egp,
          clauses: const [],
        ),
      );
      final taken = await contracts.add(
        ContractDraft(
          clientId: client.id,
          title: 'ماخد فاتورة',
          amountMinor: 200000,
          currency: Currency.egp,
          clauses: const [],
        ),
      );
      await contracts.add(
        ContractDraft(
          clientId: other.id,
          title: 'عميل تاني',
          amountMinor: 300000,
          currency: Currency.egp,
          clauses: const [],
        ),
      );
      await LinkContractToInvoice(contracts)(
        contractId: taken.id,
        invoiceId: await storedInvoice(client.id),
      );

      final linkable = await contracts.getLinkableForClient(client.id);
      expect(linkable.map((c) => c.id), [free.id]);
    },
  );

  test('deleting the invoice unlinks the contract and keeps it', () async {
    final contractId = await storedContract();
    final contract = (await contracts.getById(contractId))!;
    final invoiceId = await storedInvoice(contract.clientId);
    await LinkContractToInvoice(contracts)(
      contractId: contractId,
      invoiceId: invoiceId,
    );

    await invoices.remove(invoiceId);

    final after = (await contracts.getById(contractId))!;
    expect(after.invoiceId, isNull);
    expect(await contracts.getAll(), hasLength(1));
  });

  test('the database refuses two invoices for one contract', () async {
    final contractId = await storedContract();
    final contract = (await contracts.getById(contractId))!;
    final first = await storedInvoice(contract.clientId);
    await LinkContractToInvoice(contracts)(
      contractId: contractId,
      invoiceId: first,
    );
    final second = await storedInvoice(contract.clientId);

    await expectLater(
      db.update(
        'invoices',
        {'contract_id': contractId},
        where: 'id = ?',
        whereArgs: [second],
      ),
      throwsA(anything),
    );
  });
}
