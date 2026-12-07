import '../../../core/money/money_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/text_isolation.dart';
import 'entities/reminder_draft.dart';
import 'entities/reminder_language.dart';
import 'entities/reminder_tone.dart';

/// Writes the reminder in the chosen tone and language, with the invoice facts
/// filled in.
abstract final class ReminderMessage {
  static String of({
    required ReminderDraft draft,
    required ReminderTone tone,
    required ReminderLanguage language,
  }) {
    final isArabic = language == ReminderLanguage.arabic;
    final name = draft.clientName.trim();
    final description = draft.description.trim();
    final amount = MoneyFormatter.label(
      draft.amountMinor,
      draft.currency,
      isArabic: isArabic,
    );
    final date = AppDateFormatter.short(draft.dueDate, isArabic ? 'ar' : 'en');
    return isArabic
        ? _arabic(
            name: name,
            description: description,
            amount: isolate(amount),
            date: date,
            tone: tone,
          )
        : _english(
            name: name,
            description: description,
            amount: amount,
            date: date,
            tone: tone,
          );
  }

  static String _arabic({
    required String name,
    required String description,
    required String amount,
    required String date,
    required ReminderTone tone,
  }) {
    final greeting = name.isEmpty ? 'أهلًا' : 'أهلًا $name';
    final invoice = description.isEmpty
        ? 'فاتورة'
        : 'فاتورة ${isolate('"$description"')}';
    return switch (tone) {
      ReminderTone.gentle =>
        '$greeting، أتمنى تكون بخير. تذكير ودّي إن $invoice بمبلغ $amount '
            'بتستحق يوم $date. لو محتاج أي تفاصيل أنا تحت أمرك. شكرًا ليك.',
      ReminderTone.neutral =>
        '$greeting، تذكير إن $invoice بمبلغ $amount بتستحق يوم $date. '
            'لو محتاج أي تفاصيل أنا تحت أمرك. شكرًا.',
      ReminderTone.firm =>
        '$greeting، $invoice بمبلغ $amount كان المفروض تتدفع يوم $date. '
            'محتاج أعرف موقف الدفع، ولو فيه أي مشكلة قولّي. شكرًا.',
    };
  }

  static String _english({
    required String name,
    required String description,
    required String amount,
    required String date,
    required ReminderTone tone,
  }) {
    final greeting = name.isEmpty ? 'Hi' : 'Hi $name';
    final invoice = description.isEmpty
        ? 'your invoice'
        : 'the invoice for "$description"';
    return switch (tone) {
      ReminderTone.gentle =>
        '$greeting, hope you are doing well. A friendly reminder that '
            '$invoice of $amount is due on $date. Let me know if you need any '
            'details. Thanks.',
      ReminderTone.neutral =>
        '$greeting, a reminder that $invoice of $amount is due on $date. '
            'Let me know if you need any details. Thanks.',
      ReminderTone.firm =>
        '$greeting, $invoice of $amount was due on $date. I need to know '
            'where the payment stands, and if there is an issue please tell '
            'me. Thanks.',
    };
  }
}
