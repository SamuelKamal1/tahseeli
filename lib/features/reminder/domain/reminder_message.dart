import '../../../core/money/money_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/text_isolation.dart';
import 'entities/reminder_draft.dart';
import 'entities/reminder_language.dart';
import 'entities/reminder_tone.dart';

/// Writes the reminder in the chosen tone and language, with the invoice facts
/// filled in: what it was for, what it cost, what was paid and what is left.
abstract final class ReminderMessage {
  static String of({
    required ReminderDraft draft,
    required ReminderTone tone,
    required ReminderLanguage language,
  }) {
    final isArabic = language == ReminderLanguage.arabic;
    final name = draft.clientName.trim();
    final description = draft.description.trim();
    // In Arabic a non-breaking space keeps the currency glued to its number, so
    // a line never breaks between "4,000" and "ج.م" in the client's chat.
    String money(int minor) {
      final label = MoneyFormatter.label(
        minor,
        draft.currency,
        isArabic: isArabic,
      );
      return isArabic ? label.replaceAll(' ', '\u00A0') : label;
    }

    final date = AppDateFormatter.short(draft.dueDate, isArabic ? 'ar' : 'en');
    // Isolates keep amounts in order inside the Arabic sentence; English needs
    // none.
    String inText(String value) => isArabic ? isolate(value) : value;
    final paid = draft.hasPayment ? inText(money(draft.paidMinor)) : null;
    final remaining = draft.hasPayment
        ? inText(money(draft.remainingMinor))
        : null;
    return isArabic
        ? _arabic(
            name: name,
            description: description,
            amount: inText(money(draft.amountMinor)),
            paid: paid,
            remaining: remaining,
            date: date,
            tone: tone,
          )
        : _english(
            name: name,
            description: description,
            amount: money(draft.amountMinor),
            paid: paid,
            remaining: remaining,
            date: date,
            tone: tone,
          );
  }

  static String _arabic({
    required String name,
    required String description,
    required String amount,
    required String? paid,
    required String? remaining,
    required String date,
    required ReminderTone tone,
  }) {
    final greeting = name.isEmpty ? 'أهلًا' : 'أهلًا $name';
    final invoice = description.isEmpty
        ? 'فاتورة'
        : 'فاتورة ${isolate('«$description»')}';
    // What was paid and what is left, only once something was paid.
    final split = paid == null || remaining == null
        ? ''
        : '، اتدفع منها $paid وفاضل $remaining';
    return switch (tone) {
      ReminderTone.gentle =>
        '$greeting، أتمنى تكون بخير. تذكير ودّي إن $invoice بمبلغ $amount'
            '$split، بتستحق يوم $date. لو محتاج أي تفاصيل أنا تحت أمرك. '
            'شكرًا ليك.',
      ReminderTone.neutral =>
        '$greeting، تذكير إن $invoice بمبلغ $amount$split، بتستحق يوم $date. '
            'لو محتاج أي تفاصيل أنا تحت أمرك. شكرًا.',
      ReminderTone.firm =>
        '$greeting، $invoice بمبلغ $amount$split، كان المفروض تتدفع يوم $date. '
            'محتاج أعرف موقف الدفع، ولو فيه أي مشكلة قولّي. شكرًا.',
    };
  }

  static String _english({
    required String name,
    required String description,
    required String amount,
    required String? paid,
    required String? remaining,
    required String date,
    required ReminderTone tone,
  }) {
    final greeting = name.isEmpty ? 'Hi' : 'Hi $name';
    final invoice = description.isEmpty
        ? 'your invoice'
        : 'the invoice for "$description"';
    // What was paid and what is left, only once something was paid.
    final split = paid == null || remaining == null
        ? ''
        : ' has $paid paid and $remaining left';
    return switch (tone) {
      ReminderTone.gentle =>
        '$greeting, hope you are doing well. A friendly reminder that '
            '$invoice of $amount$split, due on $date. Let me know if you need '
            'any details. Thanks.',
      ReminderTone.neutral =>
        '$greeting, a reminder that $invoice of $amount$split, due on $date. '
            'Let me know if you need any details. Thanks.',
      ReminderTone.firm =>
        '$greeting, $invoice of $amount$split, and was due on $date. I need to '
            'know where the payment stands, and if there is an issue please '
            'tell me. Thanks.',
    };
  }
}
