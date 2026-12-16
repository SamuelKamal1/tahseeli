import 'package:sqflite/sqflite.dart';

import '../../domain/entities/invoice.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../mappers/invoice_mapper.dart';

class SqliteInvoiceRepository implements InvoiceRepository {
  const SqliteInvoiceRepository(this._db);

  final Database _db;

  @override
  Future<Invoice> save(Invoice invoice) async {
    final values = InvoiceMapper.toMap(invoice);
    final id = invoice.id;
    if (id == null) {
      final newId = await _db.insert('invoices', values);
      return invoice.copyWith(id: newId);
    }
    final updated = await _db.update(
      'invoices',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) throw StateError('Invoice $id does not exist');
    return invoice;
  }

  @override
  Future<Invoice?> getById(int id) async {
    final rows = await _db.query(
      'invoices',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : InvoiceMapper.fromMap(rows.first);
  }

  @override
  Future<void> remove(int id) async {
    await _db.delete('invoices', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Invoice>> getAll() async {
    final rows = await _db.query('invoices', orderBy: 'due_date ASC');
    return rows.map(InvoiceMapper.fromMap).toList();
  }
}
