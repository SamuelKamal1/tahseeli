import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/features/reminder/domain/whatsapp_link.dart';

void main() {
  group('WhatsappLink.digits', () {
    test('turns a local Egyptian number into its international form', () {
      expect(WhatsappLink.digits('01012345678'), '201012345678');
    });

    test('keeps a number that already carries its country code', () {
      expect(WhatsappLink.digits('+201012345678'), '201012345678');
      expect(WhatsappLink.digits('+44 7700 900123'), '447700900123');
      expect(WhatsappLink.digits('00201012345678'), '201012345678');
    });

    test('removes spaces, dashes and brackets', () {
      expect(WhatsappLink.digits(' 0101-234 5678 '), '201012345678');
    });

    test('answers null when there is no number', () {
      expect(WhatsappLink.digits(null), isNull);
      expect(WhatsappLink.digits('   '), isNull);
    });
  });

  group('WhatsappLink.forMessage', () {
    test('opens the client chat with the message ready', () {
      final uri = WhatsappLink.forMessage(
        whatsapp: '01012345678',
        message: 'أهلًا أحمد، تذكير بفاتورتك',
      );
      expect(uri.host, 'wa.me');
      expect(uri.path, '/201012345678');
      expect(uri.queryParameters['text'], 'أهلًا أحمد، تذكير بفاتورتك');
    });

    test('opens WhatsApp itself when the client has no number', () {
      final uri = WhatsappLink.forMessage(whatsapp: null, message: 'Hi');
      expect(uri.path, isEmpty);
      expect(uri.queryParameters['text'], 'Hi');
    });
  });
}
