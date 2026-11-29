import 'package:material_ui/material_ui.dart';

import '../../domain/entities/invoice_status.dart';
import '../utils/invoice_status_style.dart';

/// Small status pill under the amount: "قرب يستحق", "متأخر 12 يوم", "مدفوع".
class InvoiceStatusBadge extends StatelessWidget {
  const InvoiceStatusBadge({
    super.key,
    required this.label,
    required this.status,
  });

  final String label;
  final InvoiceStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: InvoiceStatusStyle.badgeBackground(status),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: InvoiceStatusStyle.badgeForeground(status),
        ),
      ),
    );
  }
}
