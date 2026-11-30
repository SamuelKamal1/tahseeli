import 'package:sqflite/sqflite.dart';

import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../mappers/payment_mapper.dart';

class SqlitePaymentRepository implements PaymentRepository {
  const SqlitePaymentRepository(this._db);

  final Database _db;

  @override
  Future<Payment> add(Payment payment) async {
    final id = await _db.insert('payments', PaymentMapper.toMap(payment));
    return payment.copyWith(id: id);
  }

  @override
  Future<void> remove(int id) async {
    await _db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Payment>> getAll() async {
    final rows = await _db.query('payments', orderBy: 'paid_on ASC, id ASC');
    return rows.map(PaymentMapper.fromMap).toList();
  }
}
