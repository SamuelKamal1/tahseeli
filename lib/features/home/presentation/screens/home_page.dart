import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_only.dart';
import '../../../invoice_form/presentation/screens/invoice_form_page.dart';
import '../../data/mock/mock_home_data.dart';
import '../../domain/entities/home_filter.dart';
import '../../domain/entities/home_invoice.dart';
import '../../domain/entities/home_summary.dart';
import '../../domain/entities/invoice_sort.dart';
import '../../domain/entities/invoice_status.dart';
import '../../domain/home_invoice_query.dart';
import 'home_view.dart';

/// Home tab. Reads mock rows for now; the logic phase swaps in repositories
/// and a bloc without changing [HomeView].
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DateTime _today = dateOnly(DateTime.now());
  HomeFilter _filter = HomeFilter.all;
  InvoiceSort _sort = InvoiceSort.urgency;

  void _openInvoiceForm() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const InvoiceFormPage()));
  }

  @override
  Widget build(BuildContext context) {
    final invoices = MockHomeData.invoices(_today);
    final summary = HomeSummary.fromInvoices(
      invoices,
      now: _today,
      lastMonthCollectedMinor: MockHomeData.lastMonthCollectedMinor,
    );
    return HomeView(
      summary: summary,
      invoices: HomeInvoiceQuery.apply(invoices, filter: _filter, sort: _sort),
      filter: _filter,
      sort: _sort,
      attentionCount: _attentionCount(invoices),
      today: _today,
      onFilterChanged: (filter) => setState(() => _filter = filter),
      onSortChanged: (sort) => setState(() => _sort = sort),
      onAddInvoice: _openInvoiceForm,
    );
  }

  int _attentionCount(List<HomeInvoice> invoices) =>
      invoices.where((invoice) => invoice.status != InvoiceStatus.paid).length;
}
