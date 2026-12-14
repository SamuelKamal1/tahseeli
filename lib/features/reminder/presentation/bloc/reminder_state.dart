import 'package:equatable/equatable.dart';

import '../../domain/entities/reminder_language.dart';
import '../../domain/entities/reminder_tone.dart';
import 'reminder_feedback.dart';

class ReminderState extends Equatable {
  const ReminderState({
    required this.tone,
    required this.language,
    required this.message,
    this.isEdited = false,
    this.isSending = false,
    this.feedback,
  });

  final ReminderTone tone;
  final ReminderLanguage language;

  /// The message as it reads on screen, and the one that gets sent.
  final String message;

  /// True once the user's words differ from the written message.
  final bool isEdited;

  /// True while the message is being handed to WhatsApp.
  final bool isSending;

  /// The last thing the user should hear about, shown once by the screen.
  final ReminderFeedback? feedback;

  bool get canSend => !isSending && message.trim().isNotEmpty;

  ReminderState copyWith({
    ReminderTone? tone,
    ReminderLanguage? language,
    String? message,
    bool? isEdited,
    bool? isSending,
    ReminderFeedback? feedback,
  }) {
    return ReminderState(
      tone: tone ?? this.tone,
      language: language ?? this.language,
      message: message ?? this.message,
      isEdited: isEdited ?? this.isEdited,
      isSending: isSending ?? this.isSending,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [
    tone,
    language,
    message,
    isEdited,
    isSending,
    feedback,
  ];
}
