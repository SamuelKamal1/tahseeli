import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/contract_status.dart';

/// Colours for a contract's status: quiet while it is a draft, amber once it is
/// with the client, green after it comes back signed.
abstract final class ContractStatusStyle {
  static Color badgeBackground(ContractStatus status) => switch (status) {
    ContractStatus.draft => AppColors.background,
    ContractStatus.sent => AppColors.amberBg,
    ContractStatus.signed => AppColors.greenBg,
  };

  static Color badgeForeground(ContractStatus status) => switch (status) {
    ContractStatus.draft => AppColors.muted,
    ContractStatus.sent => AppColors.amber,
    ContractStatus.signed => AppColors.greenText,
  };

  static Color avatarBackground(ContractStatus status) =>
      badgeBackground(status);

  static Color avatarForeground(ContractStatus status) =>
      badgeForeground(status);
}
