import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tahseeli/core/database/app_database.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/contracts/data/repositories/sqlite_contract_repository.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_clause.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_draft.dart';
import 'package:tahseeli/features/contracts/domain/entities/contract_status.dart';
import 'package:tahseeli/features/invoice_form/data/repositories/sqlite_client_repository.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late SqliteContractRepository contracts;
  late SqliteClientRepository clients;

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    contracts = SqliteContractRepository(db);
    clients = SqliteClientRepository(db);
  });

  tearDown(() => db.close());

  test('a stored contract comes back with its client and clauses', () async {
    final client = await clients.add(name: 'شركة مدار');
    final stored = await contracts.add(
      ContractDraft(
        clientId: client.id,
        title: 'تصميم هوية بصرية',
        amountMinor: 1200000,
        currency: Currency.egp,
        clauses: const [
          ContractClause(
            textAr: 'يتم الدفع خلال 15 يوم من تسليم العمل',
            textEn: 'Payment is due within 15 days of delivery',
          ),
          ContractClause(
            textAr: 'دفعة مقدمة 50% قبل بدء العمل',
            textEn: '50% is paid upfront before the work starts',
          ),
        ],
      ),
    );

    expect(stored.status, ContractStatus.draft);
    final all = await contracts.getAll();
    expect(all, hasLength(1));
    expect(all.single.clientName, 'شركة مدار');
    expect(all.single.title, 'تصميم هوية بصرية');
    expect(all.single.amountMinor, 1200000);
    expect(all.single.currency, Currency.egp);
    expect(all.single.clauses, hasLength(2));
    expect(
      all.single.clauses.first.textEn,
      'Payment is due within 15 days of delivery',
    );
  });

  test('the clause list starts with the five suggestions', () async {
    final terms = await contracts.getTerms();

    expect(terms, hasLength(5));
    expect(terms.first.textAr, 'يتم الدفع خلال 15 يوم من تسليم العمل');
    expect(terms.first.isCustom, isFalse);
    expect(
      terms.last.textEn,
      'Ownership passes to the client once the full amount is paid',
    );
  });

  test('newest contract comes first', () async {
    final client = await clients.add(name: 'أحمد سامي');
    for (final title in ['أول عقد', 'تاني عقد']) {
      await contracts.add(
        ContractDraft(
          clientId: client.id,
          title: title,
          amountMinor: 100000,
          currency: Currency.egp,
          clauses: const [],
        ),
      );
    }

    final all = await contracts.getAll();
    expect(all.map((c) => c.title), ['تاني عقد', 'أول عقد']);
  });

  test('a contract that cannot be stored leaves nothing behind', () async {
    await expectLater(
      contracts.add(
        ContractDraft(
          clientId: 999,
          title: 'عقد بلا عميل',
          amountMinor: 100000,
          currency: Currency.egp,
          clauses: const [],
        ),
      ),
      throwsA(anything),
    );
    expect(await contracts.getAll(), isEmpty);
  });
}
