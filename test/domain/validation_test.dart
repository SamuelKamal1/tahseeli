import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/client.dart';
import 'package:tahseeli/features/invoice_form/domain/validation/field_error.dart';
import 'package:tahseeli/features/invoice_form/domain/validation/invoice_form_validator.dart';
import 'package:tahseeli/features/invoice_form/domain/validation/whatsapp_validator.dart';

void main() {
  const client = Client(id: 1, name: 'Sara');

  group('InvoiceFormValidator', () {
    test('requires client and amount', () {
      final errors = InvoiceFormValidator.validate(
        client: null,
        amountText: '',
      );
      expect(errors.client, FieldError.required);
      expect(errors.amount, FieldError.required);
      expect(errors.hasAny, isTrue);
    });

    test('zero or malformed amount is invalid', () {
      expect(
        InvoiceFormValidator.validate(client: client, amountText: '0').amount,
        FieldError.invalid,
      );
      expect(
        InvoiceFormValidator.validate(client: client, amountText: '.').amount,
        FieldError.invalid,
      );
    });

    test('valid input has no errors', () {
      final errors = InvoiceFormValidator.validate(
        client: client,
        amountText: '10.5',
      );
      expect(errors.hasAny, isFalse);
    });
  });

  group('WhatsappValidator', () {
    test('normalizes separators and empty input', () {
      expect(
        WhatsappValidator.normalize(' +20 100-000 0001 '),
        '+201000000001',
      );
      expect(WhatsappValidator.normalize('   '), isNull);
      expect(WhatsappValidator.normalize(null), isNull);
    });

    test('accepts 8-15 digits with optional plus', () {
      expect(WhatsappValidator.isValid('+201000000001'), isTrue);
      expect(WhatsappValidator.isValid('01000000001'), isTrue);
      expect(WhatsappValidator.isValid('123'), isFalse);
      expect(WhatsappValidator.isValid('+20abc00000001'), isFalse);
      expect(WhatsappValidator.isValid('1234567890123456'), isFalse);
    });
  });
}
