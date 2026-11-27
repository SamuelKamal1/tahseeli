import 'package:material_ui/material_ui.dart';

import 'app/tahseeli_app.dart';
import 'core/database/app_database.dart';
import 'features/invoice_form/data/repositories/sqlite_client_repository.dart';
import 'features/invoice_form/data/repositories/sqlite_invoice_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.open();
  runApp(
    TahseeliApp(
      clientRepository: SqliteClientRepository(database),
      invoiceRepository: SqliteInvoiceRepository(database),
    ),
  );
}
