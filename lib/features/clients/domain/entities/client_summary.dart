import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/utils/name_initial.dart';
import '../../../../core/utils/search_text.dart';

/// One row of the clients list: the client plus what he still owes.
class ClientSummary extends Equatable {
  const ClientSummary({
    required this.id,
    required this.name,
    required this.openInvoiceCount,
    required this.hasOverdue,
    required this.outstandingMinor,
    this.currency = Currency.egp,
  });

  final int id;
  final String name;

  /// Invoices that are not fully paid.
  final int openInvoiceCount;

  /// At least one of those invoices is past its due date.
  final bool hasOverdue;

  /// What is left to collect, after partial payments.
  final int outstandingMinor;

  final Currency currency;

  bool get hasOutstanding => outstandingMinor > 0;

  /// True when [query] matches the name, however it was typed: an empty query
  /// matches everything.
  bool matchesQuery(String query) {
    final folded = searchFold(query);
    return folded.isEmpty || searchFold(name).contains(folded);
  }

  /// First letter of the name, shown in the row avatar.
  String get initial => initialOf(name);

  @override
  List<Object?> get props => [
    id,
    name,
    openInvoiceCount,
    hasOverdue,
    outstandingMinor,
    currency,
  ];
}
