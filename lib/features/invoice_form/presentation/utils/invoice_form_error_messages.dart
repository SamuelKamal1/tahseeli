import '../../../../core/l10n/app_strings.dart';
import '../../domain/validation/field_error.dart';

/// Maps domain validation errors to localized messages.
abstract final class InvoiceFormErrorMessages {
  static String? client(AppStrings strings, FieldError? error) =>
      error == null ? null : strings.clientRequired;

  static String? amount(AppStrings strings, FieldError? error) =>
      switch (error) {
        null => null,
        FieldError.required => strings.amountRequired,
        FieldError.invalid => strings.amountInvalid,
      };
}
