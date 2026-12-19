import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import '../../../invoice_form/domain/entities/client.dart';

/// What the form opens with when it is started from an invoice: the invoice
/// already knows the client, the title and the money, so it is typed once.
class ContractSeed extends Equatable {
  const ContractSeed({
    required this.client,
    required this.title,
    required this.amountMinor,
    required this.currency,
  });

  final Client client;
  final String title;
  final int amountMinor;
  final Currency currency;

  @override
  List<Object?> get props => [client, title, amountMinor, currency];
}
