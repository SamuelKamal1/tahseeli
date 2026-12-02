import 'package:equatable/equatable.dart';

import '../../../../core/utils/name_initial.dart';
import '../../../../core/utils/search_text.dart';

/// One row of the clients list: the client plus what he still owes.
///
/// Money is kept per currency because it is collected per currency: a client
/// can owe pounds on one invoice and dollars on another, and the two are never
/// added together.
class ClientSummary extends Equatable {
  const ClientSummary({
    required this.id,
    required this.name,
    required this.openInvoiceCount,
    required this.hasOverdue,
    this.outstandingEgpMinor = 0,
    this.outstandingUsdMinor = 0,
  });

  final int id;
  final String name;

  /// Invoices that are not fully paid.
  final int openInvoiceCount;

  /// At least one of those invoices is past its due date.
  final bool hasOverdue;

  /// What is left to collect in pounds, after partial payments.
  final int outstandingEgpMinor;

  /// What is left to collect in dollars, after partial payments.
  final int outstandingUsdMinor;

  bool get hasEgpOutstanding => outstandingEgpMinor > 0;

  bool get hasUsdOutstanding => outstandingUsdMinor > 0;

  bool get hasOutstanding => hasEgpOutstanding || hasUsdOutstanding;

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
    outstandingEgpMinor,
    outstandingUsdMinor,
  ];
}
