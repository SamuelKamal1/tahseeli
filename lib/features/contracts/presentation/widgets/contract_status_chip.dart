import 'package:material_ui/material_ui.dart';

import '../../domain/entities/contract_status.dart';
import '../utils/contract_status_style.dart';

/// Small pill under the amount: "مسودة", "متبعت للعميل", "موقّع".
class ContractStatusChip extends StatelessWidget {
  const ContractStatusChip({
    super.key,
    required this.label,
    required this.status,
  });

  final String label;
  final ContractStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: ContractStatusStyle.badgeBackground(status),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: ContractStatusStyle.badgeForeground(status),
        ),
      ),
    );
  }
}
