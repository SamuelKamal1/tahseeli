import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/client.dart';
import 'client_list_tile.dart';

/// Bottom sheet listing clients. Pops with the chosen [Client].
class ClientPickerSheet extends StatelessWidget {
  const ClientPickerSheet({super.key, required this.clients, this.selectedId});

  final List<Client> clients;
  final String? selectedId;

  static Future<Client?> show(
    BuildContext context, {
    required List<Client> clients,
    String? selectedId,
  }) {
    return showModalBottomSheet<Client>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ClientPickerSheet(clients: clients, selectedId: selectedId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding, 16, AppDimens.screenPadding, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.chooseClient,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: clients.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return ClientListTile(
                    client: client,
                    selected: client.id == selectedId,
                    onTap: () => Navigator.of(context).pop(client),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            // Adding a client is its own feature; shown disabled until then.
            Opacity(
              opacity: 0.5,
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 10),
                  Text(
                    strings.addNewClient,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.greenText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
