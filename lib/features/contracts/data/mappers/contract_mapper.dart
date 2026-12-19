import '../../../../core/money/currency.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/contract_clause.dart';
import '../../domain/entities/contract_status.dart';

/// Turns contract rows into [Contract]s and back.
abstract final class ContractMapper {
  static Contract fromRow(
    Map<String, Object?> row, {
    required List<ContractClause> clauses,
  }) {
    return Contract(
      id: row['id']! as int,
      clientId: row['client_id']! as int,
      clientName: row['client_name']! as String,
      title: row['title']! as String,
      amountMinor: row['amount_minor']! as int,
      currency: Currency.values.byName(row['currency']! as String),
      status: ContractStatus.values.byName(row['status']! as String),
      clauses: clauses,
      invoiceId: row['invoice_id'] as int?,
      invoiceTitle: row['invoice_title'] as String?,
    );
  }

  static Map<String, Object?> toRow({
    required int clientId,
    required String title,
    required int amountMinor,
    required Currency currency,
    required ContractStatus status,
    required int createdAt,
  }) {
    return {
      'client_id': clientId,
      'title': title,
      'amount_minor': amountMinor,
      'currency': currency.name,
      'status': status.name,
      'created_at': createdAt,
    };
  }

  static ContractClause clauseFromRow(Map<String, Object?> row) =>
      ContractClause(
        textAr: row['text_ar']! as String,
        textEn: row['text_en']! as String,
      );
}
