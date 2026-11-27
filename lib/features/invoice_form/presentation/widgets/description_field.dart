import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/field_label.dart';

/// Optional description. Owns the text controller, seeded from [initialText].
class DescriptionField extends StatefulWidget {
  const DescriptionField({
    super.key,
    required this.initialText,
    required this.onChanged,
  });

  final String initialText;
  final ValueChanged<String> onChanged;

  @override
  State<DescriptionField> createState() => _DescriptionFieldState();
}

class _DescriptionFieldState extends State<DescriptionField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final radius = BorderRadius.circular(AppDimens.fieldRadius);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: AppDimens.borderWidth),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(strings.description),
        SizedBox(
          height: AppDimens.fieldHeight,
          child: TextField(
            controller: _controller,
            onChanged: widget.onChanged,
            maxLength: 120,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              maxLength,
            }) => null,
            textInputAction: TextInputAction.done,
            style: const TextStyle(fontSize: 15, color: AppColors.foreground),
            decoration: InputDecoration(
              hintText: strings.descriptionHint,
              hintStyle: const TextStyle(color: AppColors.muted),
              filled: true,
              fillColor: AppColors.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              enabledBorder: border(AppColors.border),
              focusedBorder: border(AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
