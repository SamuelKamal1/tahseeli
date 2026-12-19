import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the on-device SQLite database and owns its schema.
abstract final class AppDatabase {
  static const fileName = 'tahseeli.db';
  static const version = 3;

  /// Opens the database. Pass [path] (or [inMemoryDatabasePath]) in tests.
  static Future<Database> open({String? path, DatabaseFactory? factory}) async {
    final dbFactory = factory ?? databaseFactory;
    final resolved =
        path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    return dbFactory.openDatabase(
      resolved,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        whatsapp TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL REFERENCES clients(id),
        amount_minor INTEGER NOT NULL,
        currency TEXT NOT NULL,
        description TEXT NOT NULL,
        due_date TEXT NOT NULL,
        auto_reminder INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_invoices_due_date ON invoices(due_date)',
    );
    await _createPaymentTables(db);
    await _createContractTables(db);
  }

  /// Version 2 adds payments and the settings the user owns.
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) await _createPaymentTables(db);
    if (oldVersion < 3) await _createContractTables(db);
  }

  static Future<void> _createPaymentTables(Database db) async {
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
        amount_minor INTEGER NOT NULL,
        paid_on TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_payments_invoice ON payments(invoice_id)',
    );
    await db.execute('CREATE INDEX idx_payments_paid_on ON payments(paid_on)');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Version 3 adds contracts, the clauses inside each one, and the reusable
  /// clause list the form offers.
  static Future<void> _createContractTables(Database db) async {
    await db.execute('''
      CREATE TABLE contracts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL REFERENCES clients(id),
        title TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        signed_at TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_contracts_client ON contracts(client_id)',
    );
    await db.execute('''
      CREATE TABLE contract_clauses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contract_id INTEGER NOT NULL REFERENCES contracts(id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        text_ar TEXT NOT NULL,
        text_en TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_contract_clauses_contract '
      'ON contract_clauses(contract_id)',
    );
    await db.execute('''
      CREATE TABLE contract_terms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        position INTEGER NOT NULL,
        text_ar TEXT NOT NULL,
        text_en TEXT NOT NULL,
        is_custom INTEGER NOT NULL
      )
    ''');
    await _seedContractTerms(db);
  }

  /// The suggestions the design shows, so a new install opens with them ready.
  static Future<void> _seedContractTerms(Database db) async {
    const suggestions = [
      (
        'يتم الدفع خلال 15 يوم من تسليم العمل',
        'Payment is due within 15 days of delivery',
      ),
      (
        'دفعة مقدمة 50% قبل بدء العمل',
        '50% is paid upfront before the work starts',
      ),
      (
        'التعديلات تشمل 3 جولات، وأي تعديل إضافي بيتسعّر لوحده',
        'Revisions cover 3 rounds, and any extra round is priced on its own',
      ),
      (
        'في حالة التأخير عن الدفع، يتم إيقاف العمل لحين السداد',
        'If payment is late, the work pauses until it is settled',
      ),
      (
        'حقوق الملكية تنتقل للعميل بعد سداد كامل المبلغ',
        'Ownership passes to the client once the full amount is paid',
      ),
    ];
    for (var index = 0; index < suggestions.length; index++) {
      final (textAr, textEn) = suggestions[index];
      await db.insert('contract_terms', {
        'position': index,
        'text_ar': textAr,
        'text_en': textEn,
        'is_custom': 0,
      });
    }
  }
}
