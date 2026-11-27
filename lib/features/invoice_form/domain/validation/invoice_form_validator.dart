import '../../../../core/utils/amount_parser.dart';
import '../entities/client.dart';
import 'field_error.dart';
import 'invoice_form_errors.dart';

abstract final class InvoiceFormValidator {
  static InvoiceFormErrors validate({
    required Client? client,
    required String amountText,
  }) {
    return InvoiceFormErrors(
      client: client == null ? FieldError.required : null,
      amount: _amountError(amountText),
    );
  }

  static FieldError? _amountError(String text) {
    if (text.trim().isEmpty) return FieldError.required;
    final minor = AmountParser.toMinor(text);
    if (minor == null || minor <= 0) return FieldError.invalid;
    return null;
  }
}
