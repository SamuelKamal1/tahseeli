import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// The line under the preview: how to edit the message, and the one action
/// that fits the moment (done while writing, restore once it was changed).
class MessageEditBar extends StatelessWidget {
  const MessageEditBar({
    super.key,
    required this.isEditing,
    required this.isEdited,
    required this.onDone,
    required this.onRestore,
  });

  final bool isEditing;
  final bool isEdited;
  final VoidCallback onDone;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final hint = isEditing
        ? strings.reminderEditing
        : isEdited
        ? strings.reminderEdited
        : strings.reminderEditHint;
    final action = isEditing
        ? strings.reminderDone
        : isEdited
        ? strings.reminderRestore
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            isEditing ? Icons.edit_rounded : Icons.edit_outlined,
            size: 15,
            color: isEditing ? AppColors.primary : AppColors.muted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              hint,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: isEditing ? onDone : onRestore,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              child: Text(action),
            ),
        ],
      ),
    );
  }
}
