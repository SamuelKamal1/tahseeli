import 'package:sqflite/sqflite.dart';

import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../mappers/client_mapper.dart';

class SqliteClientRepository implements ClientRepository {
  const SqliteClientRepository(this._db);

  final Database _db;

  @override
  Future<List<Client>> getAll() async {
    final rows = await _db.query('clients', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(ClientMapper.fromMap).toList();
  }

  @override
  Future<Client?> getById(int id) async {
    final rows = await _db.query(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : ClientMapper.fromMap(rows.first);
  }

  @override
  Future<Client> add({required String name, String? whatsapp}) async {
    final id = await _db.insert('clients', {
      'name': name,
      'whatsapp': whatsapp,
    });
    return Client(id: id, name: name, whatsapp: whatsapp);
  }
}
