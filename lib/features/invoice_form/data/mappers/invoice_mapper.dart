import '../../../../core/money/currency.dart';
import '../../domain/entities/invoice.dart';

abstract final class InvoiceMapper {
  static Map<String, Object?> toMap(Invoice invoice) => {
    'client_id': invoice.clientId,
    'amount_minor': invoice.amountMinor,
    'currency': invoice.currency.name,
    'description': invoice.description,
    'due_date': _formatDate(invoice.dueDate),
    'auto_reminder': invoice.autoReminder ? 1 : 0,
    'created_at': invoice.createdAt.millisecondsSinceEpoch,
  };

  static Invoice fromMap(Map<String, Object?> row) => Invoice(
    id: row['id'] as int,
    clientId: row['client_id'] as int,
    amountMinor: row['amount_minor'] as int,
    currency: Currency.values.byName(row['currency'] as String),
    description: row['description'] as String,
    dueDate: DateTime.parse(row['due_date'] as String),
    autoReminder: (row['auto_reminder'] as int) == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
  );

  /// yyyy-MM-dd, so the stored day never shifts with time zones.
  static String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
  }
}
