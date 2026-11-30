import 'package:equatable/equatable.dart';

import '../../domain/entities/home_filter.dart';
import '../../domain/entities/home_invoice.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/invoice_sort.dart';
import '../../domain/home_invoice_query.dart';
import 'home_feedback.dart';

enum HomeStatus { loading, ready, failed }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.invoices = const [],
    this.summary = HomeSummary.empty,
    this.attentionCount = 0,
    this.filter = HomeFilter.all,
    this.sort = InvoiceSort.urgency,
    this.egpPerUsd,
    this.feedback,
  });

  final HomeStatus status;

  /// Every row, before the filter and the sort.
  final List<HomeInvoice> invoices;
  final HomeSummary summary;

  /// Open invoices, whatever their currency: what the greeting counts.
  final int attentionCount;
  final HomeFilter filter;
  final InvoiceSort sort;
  final double? egpPerUsd;
  final HomeFeedback? feedback;

  /// The rows the list shows, in the chosen order.
  List<HomeInvoice> get visibleInvoices =>
      HomeInvoiceQuery.apply(invoices, filter: filter, sort: sort);

  HomeState copyWith({
    HomeStatus? status,
    List<HomeInvoice>? invoices,
    HomeSummary? summary,
    int? attentionCount,
    HomeFilter? filter,
    InvoiceSort? sort,
    double? egpPerUsd,
    bool clearRate = false,
    HomeFeedback? feedback,
  }) {
    return HomeState(
      status: status ?? this.status,
      invoices: invoices ?? this.invoices,
      summary: summary ?? this.summary,
      attentionCount: attentionCount ?? this.attentionCount,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      egpPerUsd: clearRate ? null : (egpPerUsd ?? this.egpPerUsd),
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [
    status,
    invoices,
    summary,
    attentionCount,
    filter,
    sort,
    egpPerUsd,
    feedback,
  ];
}
