import '../../../../core/money/currency.dart';
import 'contract_status.dart';

/// One contract as the contracts list shows it.
class ContractSummary {
  const ContractSummary({
    required this.id,
    required this.clientName,
    required this.title,
    required this.amountMinor,
    required this.currency,
    required this.status,
  });

  final int id;
  final String clientName;
  final String title;
  final int amountMinor;
  final Currency currency;
  final ContractStatus status;
}
