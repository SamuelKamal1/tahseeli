import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/client_summary.dart';

/// Square avatar with the client's first letter, tinted by what he owes.
class ClientAvatar extends StatelessWidget {
  const ClientAvatar({super.key, required this.client});

  final ClientSummary client;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors();
    return Container(
      width: AppDimens.minTouch,
      height: AppDimens.minTouch,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
      ),
      child: Text(
        client.initial,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }

  (Color, Color) _colors() {
    if (client.hasOverdue) return (AppColors.redBg, AppColors.destructive);
    if (!client.hasOutstanding) return (AppColors.greenBg, AppColors.greenText);
    return (AppColors.border, AppColors.primary);
  }
}
