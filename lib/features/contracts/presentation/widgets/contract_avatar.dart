import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/contract_status.dart';
import '../utils/contract_status_style.dart';

/// Square avatar with a document icon, tinted by the contract's status.
class ContractAvatar extends StatelessWidget {
  const ContractAvatar({super.key, required this.status});

  final ContractStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.minTouch,
      height: AppDimens.minTouch,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ContractStatusStyle.avatarBackground(status),
        borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
      ),
      child: Icon(
        Icons.description_outlined,
        size: 22,
        color: ContractStatusStyle.avatarForeground(status),
      ),
    );
  }
}
