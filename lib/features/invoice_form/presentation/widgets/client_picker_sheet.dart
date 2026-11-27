import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/client.dart';
import 'client_list_tile.dart';
import 'client_picker_result.dart';

/// Bottom sheet listing clients, with a row to add a new one.
class ClientPickerSheet extends StatelessWidget {
  const ClientPickerSheet({super.key, required this.clients, this.selectedId});

  final List<Client> clients;
  final int? selectedId;

  static Future<ClientPickerResult?> show(
    BuildContext context, {
    required List<Client> clients,
    int? selectedId,
  }) {
    return showModalBottomSheet<ClientPickerResult>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) =>
          ClientPickerSheet(clients: clients, selectedId: selectedId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          16,
          AppDimens.screenPadding,
          12,
        ),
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
                    onTap: () =>
                        Navigator.of(context).pop(ClientPicked(client)),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
              onTap: () =>
                  Navigator.of(context).pop(const AddNewClientRequested()),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimens.minTouch,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppColors.primary,
                    ),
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
            ),
          ],
        ),
      ),
    );
  }
}
