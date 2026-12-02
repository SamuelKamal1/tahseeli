import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/home_filter.dart';
import '../../domain/entities/home_invoice.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/payment_draft.dart';
import '../../domain/entities/invoice_sort.dart';
import '../widgets/empty_invoice_list_view.dart';
import '../widgets/home_fab.dart';
import '../widgets/home_header.dart';
import '../widgets/home_summary_section.dart';
import '../widgets/invoice_card.dart';
import '../widgets/invoice_filter_chips.dart';
import '../widgets/invoice_sort_sheet.dart';
import '../widgets/record_payment_sheet.dart';
import '../widgets/usd_rate_sheet.dart';

/// Home layout. The state lives in HomeBloc; this widget only draws it and
/// collects what the user taps.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.summary,
    required this.invoices,
    required this.filter,
    required this.sort,
    required this.attentionCount,
    required this.today,
    required this.onFilterChanged,
    required this.onSortChanged,
    required this.onAddInvoice,
    this.egpPerUsd,
    this.onOpenInvoice,
    this.onPaymentRecorded,
    this.onRateChanged,
  });

  final HomeSummary summary;
  final List<HomeInvoice> invoices;
  final HomeFilter filter;
  final InvoiceSort sort;
  final int attentionCount;
  final DateTime today;
  final ValueChanged<HomeFilter> onFilterChanged;
  final ValueChanged<InvoiceSort> onSortChanged;
  final VoidCallback onAddInvoice;

  /// The user's own EGP-per-USD rate, null when none is set.
  final double? egpPerUsd;

  /// Tapping an invoice row, which opens its detail screen.
  final ValueChanged<HomeInvoice>? onOpenInvoice;

  /// Called with what the user confirmed in the payment sheet.
  final void Function(HomeInvoice invoice, PaymentDraft draft)?
  onPaymentRecorded;

  /// Called with the rate the user typed, null when they removed it.
  final void Function(double? egpPerUsd)? onRateChanged;

  Future<void> _openSort(BuildContext context) async {
    final picked = await InvoiceSortSheet.show(context, selected: sort);
    if (picked != null) onSortChanged(picked);
  }

  Future<void> _recordPayment(BuildContext context, HomeInvoice invoice) async {
    final draft = await RecordPaymentSheet.show(
      context,
      clientName: invoice.clientName,
      amountMinor: invoice.amountMinor,
      currency: invoice.currency,
      remainingMinor: invoice.remainingMinor,
      today: today,
    );
    if (draft == null) return;
    onPaymentRecorded?.call(invoice, draft);
  }

  Future<void> _openRate(BuildContext context) async {
    final choice = await UsdRateSheet.show(context, currentRate: egpPerUsd);
    if (choice == null) return;
    onRateChanged?.call(choice.egpPerUsd);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HomeHeader(
              attentionCount: attentionCount,
              onOpenSort: () => _openSort(context),
              onOpenRate: onRateChanged == null
                  ? null
                  : () => _openRate(context),
            ),
            Expanded(child: _content(context)),
          ],
        ),
      ),
      floatingActionButton: HomeFab(onPressed: onAddInvoice),
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenPadding,
          ),
          child: HomeSummarySection(summary: summary, egpPerUsd: egpPerUsd),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenPadding,
          ),
          child: InvoiceFilterChips(
            selected: filter,
            onChanged: onFilterChanged,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: invoices.isEmpty
              ? const EmptyInvoiceListView()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.screenPadding,
                    0,
                    AppDimens.screenPadding,
                    96,
                  ),
                  itemCount: invoices.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => InvoiceCard(
                    invoice: invoices[index],
                    today: today,
                    onTap: onOpenInvoice == null
                        ? null
                        : () => onOpenInvoice!(invoices[index]),
                    onRecordPayment: onPaymentRecorded == null
                        ? null
                        : () => _recordPayment(context, invoices[index]),
                  ),
                ),
        ),
      ],
    );
  }
}
