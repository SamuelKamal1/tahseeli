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
      SELECT contracts.*, clients.name AS client_name,
             invoices.id AS invoice_id,
             invoices.description AS invoice_title
      FROM contracts
      JOIN clients ON clients.id = contracts.client_id
      LEFT JOIN invoices ON invoices.contract_id = contracts.id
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
      SELECT contracts.*, clients.name AS client_name,
             invoices.id AS invoice_id,
             invoices.description AS invoice_title
      FROM contracts
      JOIN clients ON clients.id = contracts.client_id
      LEFT JOIN invoices ON invoices.contract_id = contracts.id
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

  @override
  Future<Contract?> getById(int id) async {
    final contracts = await _selectContracts('contracts.id = ?', [id]);
    return contracts.isEmpty ? null : contracts.first;
  }

  @override
  Future<List<Contract>> getLinkableForClient(int clientId) => _selectContracts(
    'contracts.client_id = ? AND invoices.id IS NULL',
    [clientId],
  );

  @override
  Future<Contract?> getForInvoice(int invoiceId) async {
    final contracts = await _selectContracts('invoices.id = ?', [invoiceId]);
    return contracts.isEmpty ? null : contracts.first;
  }

  @override
  Future<void> link({required int contractId, required int invoiceId}) async {
    final taken = await _db.query(
      'invoices',
      columns: ['id'],
      where: 'contract_id = ?',
      whereArgs: [contractId],
      limit: 1,
    );
    if (taken.isNotEmpty) {
      throw StateError('This contract already has an invoice');
    }
    final rows = await _db.update(
      'invoices',
      {'contract_id': contractId},
      where: 'id = ? AND contract_id IS NULL',
      whereArgs: [invoiceId],
    );
    if (rows == 0) {
      throw StateError('This invoice already belongs to a contract');
    }
  }

  /// Contracts with their client name and invoice id, in the list's order.
  Future<List<Contract>> _selectContracts(
    String where,
    List<Object?> args,
  ) async {
    final rows = await _db.rawQuery('''
      SELECT contracts.*, clients.name AS client_name,
             invoices.id AS invoice_id,
             invoices.description AS invoice_title
      FROM contracts
      JOIN clients ON clients.id = contracts.client_id
      LEFT JOIN invoices ON invoices.contract_id = contracts.id
      WHERE $where
      ORDER BY contracts.created_at DESC, contracts.id DESC
    ''', args);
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
}
