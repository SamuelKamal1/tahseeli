import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/invoice_status.dart';

/// Colors for each invoice status. The avatar and the badge differ: an invoice
/// that is due soon has a soft green avatar but an amber badge, as in the design.
abstract final class InvoiceStatusStyle {
  static Color avatarBackground(InvoiceStatus status) => switch (status) {
    InvoiceStatus.dueSoon => AppColors.border,
    InvoiceStatus.overdue => AppColors.redBg,
    InvoiceStatus.paid => AppColors.greenBg,
  };

  static Color avatarForeground(InvoiceStatus status) => switch (status) {
    InvoiceStatus.dueSoon => AppColors.primary,
    InvoiceStatus.overdue => AppColors.destructive,
    InvoiceStatus.paid => AppColors.greenText,
  };

  static Color badgeBackground(InvoiceStatus status) => switch (status) {
    InvoiceStatus.dueSoon => AppColors.amberBg,
    InvoiceStatus.overdue => AppColors.redBg,
    InvoiceStatus.paid => AppColors.greenBg,
  };

  static Color badgeForeground(InvoiceStatus status) => switch (status) {
    InvoiceStatus.dueSoon => AppColors.amber,
    InvoiceStatus.overdue => AppColors.destructive,
    InvoiceStatus.paid => AppColors.greenText,
  };
}
