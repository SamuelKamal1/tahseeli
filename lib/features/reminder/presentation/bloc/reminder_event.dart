import '../../domain/entities/reminder_language.dart';
import '../../domain/entities/reminder_tone.dart';

/// What the reminder screen can be asked to do.
sealed class ReminderEvent {
  const ReminderEvent();
}

/// The user picked another tone.
final class ReminderToneChanged extends ReminderEvent {
  const ReminderToneChanged(this.tone);

  final ReminderTone tone;
}

/// The user picked another language for the message.
final class ReminderLanguageChanged extends ReminderEvent {
  const ReminderLanguageChanged(this.language);

  final ReminderLanguage language;
}

/// The user typed in the message.
final class ReminderMessageChanged extends ReminderEvent {
  const ReminderMessageChanged(this.message);

  final String message;
}

/// The user asked for the written message back.
final class ReminderRestoreRequested extends ReminderEvent {
  const ReminderRestoreRequested();
}

/// The user asked to open WhatsApp with the message.
final class ReminderSendRequested extends ReminderEvent {
  const ReminderSendRequested();
}
