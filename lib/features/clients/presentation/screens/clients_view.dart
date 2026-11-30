import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/client_summary.dart';
import '../widgets/client_row.dart';
import '../widgets/clients_empty_view.dart';
import '../widgets/clients_header.dart';
import '../widgets/clients_search_field.dart';

/// Draws the clients tab: header, search and the list of clients.
class ClientsView extends StatelessWidget {
  const ClientsView({
    super.key,
    required this.clients,
    required this.totalClients,
    required this.outstandingMinor,
    required this.onQueryChanged,
    required this.onAddClient,
    this.isSearching = false,
  });

  /// The clients left after the search.
  final List<ClientSummary> clients;

  /// Every client, so the header counts them all.
  final int totalClients;

  final int outstandingMinor;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onAddClient;
  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ClientsHeader(
              clientCount: totalClients,
              outstandingMinor: outstandingMinor,
              onAddClient: onAddClient,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding,
              ),
              child: ClientsSearchField(onChanged: onQueryChanged),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: clients.isEmpty
                  ? ClientsEmptyView(isSearching: isSearching)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.screenPadding,
                        0,
                        AppDimens.screenPadding,
                        24,
                      ),
                      itemCount: clients.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          ClientRow(client: clients[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
