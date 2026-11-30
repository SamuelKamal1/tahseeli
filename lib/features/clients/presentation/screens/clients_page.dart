import 'package:material_ui/material_ui.dart';

import '../../../../core/money/currency.dart';
import '../../../../core/utils/search_text.dart';
import '../../../invoice_form/presentation/widgets/add_client_sheet.dart';
import '../../data/mock/mock_clients.dart';
import '../../domain/entities/client_summary.dart';
import 'clients_view.dart';

/// Clients tab. Sample data for now; the logic phase reads the database.
class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final List<ClientSummary> _clients = List.of(mockClients());
  String _query = '';

  /// Only EGP counts in the header total, like the Home cards.
  int get _outstandingMinor => _clients
      .where((client) => client.currency == Currency.egp)
      .fold(0, (sum, client) => sum + client.outstandingMinor);

  bool get _hasQuery => searchFold(_query).isNotEmpty;

  List<ClientSummary> get _visible {
    if (!_hasQuery) return _clients;
    return _clients.where((client) => client.matchesQuery(_query)).toList();
  }

  int get _nextId =>
      _clients.fold(0, (max, client) => client.id > max ? client.id : max) + 1;

  Future<void> _addClient() async {
    final data = await AddClientSheet.show(context);
    if (data == null || !mounted) return;
    setState(() {
      _clients.insert(
        0,
        ClientSummary(
          id: _nextId,
          name: data.name,
          openInvoiceCount: 0,
          hasOverdue: false,
          outstandingMinor: 0,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClientsView(
      clients: _visible,
      totalClients: _clients.length,
      outstandingMinor: _outstandingMinor,
      isSearching: _hasQuery,
      onQueryChanged: (query) => setState(() => _query = query),
      onAddClient: _addClient,
    );
  }
}
