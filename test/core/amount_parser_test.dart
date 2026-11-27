import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/utils/amount_parser.dart';
import 'package:tahseeli/core/utils/decimal_amount_formatter.dart';

void main() {
  group('AmountParser.toMinor', () {
    test('parses whole and decimal amounts', () {
      expect(AmountParser.toMinor('1250'), 125000);
      expect(AmountParser.toMinor('1250.5'), 125050);
      expect(AmountParser.toMinor('1250.05'), 125005);
      expect(AmountParser.toMinor('.5'), 50);
      expect(AmountParser.toMinor('7.'), 700);
    });

    test('rejects empty, text and more than 2 decimals', () {
      expect(AmountParser.toMinor(''), isNull);
      expect(AmountParser.toMinor('.'), isNull);
      expect(AmountParser.toMinor('abc'), isNull);
      expect(AmountParser.toMinor('1.234'), isNull);
      expect(AmountParser.toMinor('-5'), isNull);
    });
  });

  group('AmountParser.format', () {
    test('drops zero decimals and pads cents', () {
      expect(AmountParser.format(125000), '1250');
      expect(AmountParser.format(125050), '1250.50');
      expect(AmountParser.format(125005), '1250.05');
      expect(AmountParser.format(5), '0.05');
    });

    test('round trips', () {
      for (final minor in [1, 99, 100, 12345, 999999999]) {
        expect(AmountParser.toMinor(AmountParser.format(minor)), minor);
      }
    });
  });

  group('DecimalAmountFormatter', () {
    final formatter = DecimalAmountFormatter();
    TextEditingValue v(String t) => TextEditingValue(text: t);

    test('accepts valid edits and rejects invalid ones', () {
      expect(formatter.formatEditUpdate(v('12'), v('12.5')).text, '12.5');
      expect(formatter.formatEditUpdate(v('12.5'), v('12.555')).text, '12.5');
      expect(formatter.formatEditUpdate(v('12'), v('12a')).text, '12');
      expect(formatter.formatEditUpdate(v('1.5'), v('1.5.')).text, '1.5');
      expect(
        formatter.formatEditUpdate(v('123456789'), v('1234567890')).text,
        '123456789',
      );
    });
  });
}
