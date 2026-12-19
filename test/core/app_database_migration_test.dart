import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tahseeli/core/database/app_database.dart';

/// The version 4 migration shipped in a build that could leave a device with
/// the `contract_id` column already in place while its version still said 3.
/// These tests run the real migration against real SQLite files, once for each
/// state a device can be in.
void main() {
  sqfliteFfiInit();
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('tahseeli_db');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  String pathOf(String name) => '${dir.path}/$name.db';

  Future<List<String>> columnsOf(Database db, String table) async {
    final rows = await db.rawQuery('PRAGMA table_info($table)');
    return [for (final row in rows) row['name']! as String];
  }

  Future<List<String>> indexesOf(Database db, String table) async {
    final rows = await db.rawQuery('PRAGMA index_list($table)');
    return [for (final row in rows) row['name']! as String];
  }

  Future<int> versionOf(Database db) async {
    final rows = await db.rawQuery('PRAGMA user_version');
    return rows.first.values.first! as int;
  }

  Future<int> seedInvoice(Database db) => db
      .insert('clients', {'name': 'محمد سيد'})
      .then(
        (clientId) => db.insert('invoices', {
          'client_id': clientId,
          'amount_minor': 1200000,
          'currency': 'EGP',
          'description': 'تطوير تطبيق حجز',
          'due_date': '2026-12-19',
          'auto_reminder': 1,
          'created_at': DateTime(2026, 12, 19).millisecondsSinceEpoch,
        }),
      );

  /// Puts a database back into the shape a device running version 3 has.
  Future<void> makeVersion3(String path, {required bool withColumn}) async {
    final db = await AppDatabase.open(path: path, factory: databaseFactoryFfi);
    await seedInvoice(db);
    if (withColumn) {
      await db.execute('DROP INDEX IF EXISTS idx_invoices_contract');
      await db.execute('ALTER TABLE invoices DROP COLUMN contract_id');
    }
    await db.execute('PRAGMA user_version = 3');
    await db.close();
  }

  test('a fresh install has the link column and its unique index', () async {
    final db = await AppDatabase.open(
      path: pathOf('fresh'),
      factory: databaseFactoryFfi,
    );
    addTearDown(db.close);

    expect(await versionOf(db), 4);
    expect(await columnsOf(db, 'invoices'), contains('contract_id'));
    expect(await indexesOf(db, 'invoices'), contains('idx_invoices_contract'));
    expect(await db.query('contract_terms'), hasLength(5));
  });

  test(
    'a version 3 database without the column upgrades and keeps its rows',
    () async {
      final path = pathOf('v3_plain');
      await makeVersion3(path, withColumn: false);

      final db = await AppDatabase.open(
        path: path,
        factory: databaseFactoryFfi,
      );
      addTearDown(db.close);

      expect(await versionOf(db), 4);
      expect(await columnsOf(db, 'invoices'), contains('contract_id'));
      expect(
        await indexesOf(db, 'invoices'),
        contains('idx_invoices_contract'),
      );
      final invoices = await db.query('invoices');
      expect(invoices, hasLength(1));
      expect(invoices.single['description'], 'تطوير تطبيق حجز');
    },
  );

  test(
    'a version 3 database that already has the column upgrades without error',
    () async {
      final path = pathOf('v3_with_column');
      await makeVersion3(path, withColumn: true);

      final db = await AppDatabase.open(
        path: path,
        factory: databaseFactoryFfi,
      );
      addTearDown(db.close);

      expect(await versionOf(db), 4);
      expect(await columnsOf(db, 'invoices'), contains('contract_id'));
      expect(
        await indexesOf(db, 'invoices'),
        contains('idx_invoices_contract'),
      );
      expect(await db.query('invoices'), hasLength(1));
    },
  );

  test('a version 4 database reopens untouched', () async {
    final path = pathOf('v4');
    final first = await AppDatabase.open(
      path: path,
      factory: databaseFactoryFfi,
    );
    await seedInvoice(first);
    await first.close();

    final db = await AppDatabase.open(path: path, factory: databaseFactoryFfi);
    addTearDown(db.close);

    expect(await versionOf(db), 4);
    expect(await columnsOf(db, 'invoices'), contains('contract_id'));
    expect(await db.query('invoices'), hasLength(1));
    expect(await db.query('contract_terms'), hasLength(5));
  });

  test('the link stays one to one after an upgrade', () async {
    final path = pathOf('unique');
    await makeVersion3(path, withColumn: false);

    final db = await AppDatabase.open(path: path, factory: databaseFactoryFfi);
    addTearDown(db.close);

    final contractId = await db.insert('contracts', {
      'client_id': 1,
      'title': 'تصميم هوية بصرية',
      'amount_minor': 800000,
      'currency': 'EGP',
      'status': 'active',
      'created_at': DateTime(2026, 12, 19).millisecondsSinceEpoch,
    });
    await seedInvoice(db);
    await db.update('invoices', {'contract_id': contractId}, where: 'id = 1');
    await expectLater(
      db.update('invoices', {'contract_id': contractId}, where: 'id = 2'),
      throwsA(isA<DatabaseException>()),
    );
  });
}
