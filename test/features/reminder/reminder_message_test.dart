import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/utils/text_isolation.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_draft.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_language.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_tone.dart';
import 'package:tahseeli/features/reminder/domain/reminder_message.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final draft = ReminderDraft(
    clientName: 'أحمد سامي',
    description: 'تصميم الهوية البصرية',
    amountMinor: 600000,
    currency: Currency.egp,
    dueDate: DateTime(2026, 11, 30),
  );

  String message(ReminderTone tone, ReminderLanguage language) =>
      ReminderMessage.of(draft: draft, tone: tone, language: language);

  group('ReminderMessage in Arabic', () {
    test('neutral fills the name, description, amount and due date', () {
      final text = message(ReminderTone.neutral, ReminderLanguage.arabic);
      expect(text, startsWith('أهلًا أحمد سامي،'));
      expect(text, contains(isolate('"تصميم الهوية البصرية"')));
      expect(text, contains(isolate('6,000 ج.م')));
      expect(text, contains('30 نوف'));
      expect(text, contains('تذكير إن'));
    });

    test('gentle is warmer and firm asks about the payment', () {
      final gentle = message(ReminderTone.gentle, ReminderLanguage.arabic);
      final firm = message(ReminderTone.firm, ReminderLanguage.arabic);
      expect(gentle, contains('أتمنى تكون بخير'));
      expect(gentle, contains('تذكير ودّي'));
      expect(firm, contains('كان المفروض تتدفع'));
      expect(firm, contains('محتاج أعرف موقف الدفع'));
      expect(gentle, isNot(firm));
    });

    test('leaves the name out cleanly when the client has none', () {
      final text = ReminderMessage.of(
        draft: ReminderDraft(
          clientName: '   ',
          description: 'تصميم',
          amountMinor: 100000,
          currency: Currency.egp,
          dueDate: DateTime(2026, 12, 5),
        ),
        tone: ReminderTone.neutral,
        language: ReminderLanguage.arabic,
      );
      expect(text, startsWith('أهلًا، '));
    });

    test('says just "فاتورة" when the invoice has no description', () {
      final text = ReminderMessage.of(
        draft: ReminderDraft(
          clientName: 'نور',
          description: '',
          amountMinor: 100000,
          currency: Currency.egp,
          dueDate: DateTime(2026, 12, 5),
        ),
        tone: ReminderTone.neutral,
        language: ReminderLanguage.arabic,
      );
      expect(text, contains('تذكير إن فاتورة بمبلغ'));
      expect(text, isNot(contains('""')));
    });
  });

  group('ReminderMessage in English', () {
    test('neutral names the invoice, amount and date', () {
      final text = message(ReminderTone.neutral, ReminderLanguage.english);
      expect(text, startsWith('Hi أحمد سامي,'));
      expect(text, contains('the invoice for "تصميم الهوية البصرية"'));
      expect(text, contains('EGP 6,000'));
      expect(text, contains('Nov 30'));
      expect(text, contains('a reminder that'));
    });

    test('dollars keep their own label', () {
      final text = ReminderMessage.of(
        draft: ReminderDraft(
          clientName: 'Yara',
          description: 'Website UI',
          amountMinor: 45000,
          currency: Currency.usd,
          dueDate: DateTime(2026, 11, 30),
        ),
        tone: ReminderTone.firm,
        language: ReminderLanguage.english,
      );
      expect(text, contains(r'$450'));
      expect(text, contains('was due on Nov 30'));
      expect(text, contains('where the payment stands'));
    });
  });
}
