import 'package:sqflite/sqflite.dart';

import '../../domain/entities/contract.dart';
import '../../domain/entities/contract_clause.dart';
import '../../domain/entities/contract_draft.dart';
import '../../domain/entities/contract_status.dart';
import '../../domain/entities/contract_term.dart';
import '../../domain/repositories/contract_repository.dart';
import '../mappers/contract_mapper.dart';

class SqliteContractRepository implements ContractRepository {
  const SqliteContractRepository(this._db);

  final Database _db;

  @override
  Future<List<Contract>> getAll() async {
    final rows = await _db.rawQuery('''
      SELECT contracts.*, clients.name AS client_name
      FROM contracts
      JOIN clients ON clients.id = contracts.client_id
      ORDER BY contracts.created_at DESC, contracts.id DESC
    ''');
    final clauseRows = await _db.query(
      'contract_clauses',
      orderBy: 'contract_id ASC, position ASC',
    );
    final clausesByContract = <int, List<ContractClause>>{};
    for (final row in clauseRows) {
      clausesByContract
          .putIfAbsent(row['contract_id']! as int, () => [])
          .add(ContractMapper.clauseFromRow(row));
    }
    return [
      for (final row in rows)
        ContractMapper.fromRow(
          row,
          clauses: clausesByContract[row['id']! as int] ?? const [],
        ),
    ];
  }

  @override
  Future<Contract> add(ContractDraft draft) async {
    final id = await _db.transaction<int>((txn) async {
      final contractId = await txn.insert(
        'contracts',
        ContractMapper.toRow(
          clientId: draft.clientId,
          title: draft.title,
          amountMinor: draft.amountMinor,
          currency: draft.currency,
          status: ContractStatus.draft,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      for (var index = 0; index < draft.clauses.length; index++) {
        final clause = draft.clauses[index];
        await txn.insert('contract_clauses', {
          'contract_id': contractId,
          'position': index,
          'text_ar': clause.textAr,
          'text_en': clause.textEn,
        });
      }
      return contractId;
    });
    final rows = await _db.rawQuery(
      '''
      SELECT contracts.*, clients.name AS client_name
      FROM contracts
      JOIN clients ON clients.id = contracts.client_id
      WHERE contracts.id = ?
      ''',
      [id],
    );
    return ContractMapper.fromRow(rows.first, clauses: draft.clauses);
  }

  @override
  Future<List<ContractTerm>> getTerms() async {
    final rows = await _db.query(
      'contract_terms',
      orderBy: 'position ASC, id ASC',
    );
    return [
      for (final row in rows)
        ContractTerm(
          id: '${row['id']}',
          textAr: row['text_ar']! as String,
          textEn: row['text_en']! as String,
          isCustom: (row['is_custom']! as int) == 1,
        ),
    ];
  }
}
