import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/invoice_status.dart';
import '../utils/invoice_status_style.dart';

/// Square avatar with the client's first letter, tinted by status.
class InvoiceAvatar extends StatelessWidget {
  const InvoiceAvatar({super.key, required this.initial, required this.status});

  final String initial;
  final InvoiceStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.minTouch,
      height: AppDimens.minTouch,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: InvoiceStatusStyle.avatarBackground(status),
        borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: InvoiceStatusStyle.avatarForeground(status),
        ),
      ),
    );
  }
}
