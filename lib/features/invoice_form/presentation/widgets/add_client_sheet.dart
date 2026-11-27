import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/validation/whatsapp_validator.dart';
import 'new_client_data.dart';

/// Minimal add-client form: name (required) and WhatsApp number (optional).
/// The full clients feature builds on this later.
class AddClientSheet extends StatefulWidget {
  const AddClientSheet({super.key});

  static Future<NewClientData?> show(BuildContext context) {
    return showModalBottomSheet<NewClientData>(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const AddClientSheet(),
    );
  }

  @override
  State<AddClientSheet> createState() => _AddClientSheetState();
}

class _AddClientSheetState extends State<AddClientSheet> {
  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  String? _whatsappValue() =>
      WhatsappValidator.normalize(_whatsappController.text);

  bool get _nameMissing => _nameController.text.trim().isEmpty;

  bool get _whatsappInvalid {
    final value = _whatsappValue();
    return value != null && !WhatsappValidator.isValid(value);
  }

  void _submit() {
    setState(() => _submitted = true);
    if (_nameMissing || _whatsappInvalid) return;
    Navigator.of(context).pop(
      NewClientData(
        name: _nameController.text.trim(),
        whatsapp: _whatsappValue(),
      ),
    );
  }

  InputDecoration _decoration(String label, String? error) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
      borderSide: BorderSide(color: color, width: AppDimens.borderWidth),
    );
    return InputDecoration(
      labelText: label,
      errorText: error,
      filled: true,
      fillColor: AppColors.card,
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary),
      errorBorder: border(AppColors.destructive),
      focusedErrorBorder: border(AppColors.destructive),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            16,
            AppDimens.screenPadding,
            16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.newClient,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: _decoration(
                  strings.clientName,
                  _submitted && _nameMissing
                      ? strings.clientNameRequired
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _whatsappController,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: _decoration(
                  strings.whatsappOptional,
                  _submitted && _whatsappInvalid
                      ? strings.whatsappInvalid
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: strings.add, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
