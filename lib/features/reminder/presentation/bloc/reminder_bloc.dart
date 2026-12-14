import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/reminder_draft.dart';
import '../../domain/entities/reminder_language.dart';
import '../../domain/entities/reminder_tone.dart';
import '../../domain/reminder_launcher.dart';
import '../../domain/reminder_message.dart';
import 'reminder_event.dart';
import 'reminder_feedback.dart';
import 'reminder_state.dart';

/// Owns the reminder: the tone and language write the message, the user can
/// change its words, and sending hands it to WhatsApp.
class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  ReminderBloc({
    required this.draft,
    required this.launcher,
    required ReminderLanguage language,
    this.whatsapp,
  }) : super(
         ReminderState(
           tone: ReminderTone.neutral,
           language: language,
           message: ReminderMessage.of(
             draft: draft,
             tone: ReminderTone.neutral,
             language: language,
           ),
         ),
       ) {
    on<ReminderToneChanged>(_onToneChanged);
    on<ReminderLanguageChanged>(_onLanguageChanged);
    on<ReminderMessageChanged>(_onMessageChanged);
    on<ReminderRestoreRequested>(_onRestore);
    on<ReminderSendRequested>(_onSend);
  }

  final ReminderDraft draft;
  final ReminderLauncher launcher;

  /// The client's WhatsApp number, null when there is none to open.
  final String? whatsapp;
  int _feedbackId = 0;

  /// The message the tone and language write, before any edit.
  String get _writtenMessage => ReminderMessage.of(
    draft: draft,
    tone: state.tone,
    language: state.language,
  );

  /// Another tone writes the message again, which is what that control
  /// promises, so an earlier edit is replaced.
  void _onToneChanged(ReminderToneChanged event, Emitter<ReminderState> emit) {
    emit(
      state.copyWith(
        tone: event.tone,
        message: ReminderMessage.of(
          draft: draft,
          tone: event.tone,
          language: state.language,
        ),
        isEdited: false,
      ),
    );
  }

  void _onLanguageChanged(
    ReminderLanguageChanged event,
    Emitter<ReminderState> emit,
  ) {
    emit(
      state.copyWith(
        language: event.language,
        message: ReminderMessage.of(
          draft: draft,
          tone: state.tone,
          language: event.language,
        ),
        isEdited: false,
      ),
    );
  }

  void _onMessageChanged(
    ReminderMessageChanged event,
    Emitter<ReminderState> emit,
  ) {
    emit(
      state.copyWith(
        message: event.message,
        isEdited: event.message.trim() != _writtenMessage.trim(),
      ),
    );
  }

  void _onRestore(ReminderRestoreRequested event, Emitter<ReminderState> emit) {
    emit(state.copyWith(message: _writtenMessage, isEdited: false));
  }

  Future<void> _onSend(
    ReminderSendRequested event,
    Emitter<ReminderState> emit,
  ) async {
    final message = state.message.trim();
    if (message.isEmpty || state.isSending) return;

    emit(state.copyWith(isSending: true));
    var opened = false;
    try {
      opened = await launcher.open(whatsapp: whatsapp, message: message);
    } catch (_) {
      opened = false;
    }
    emit(
      state.copyWith(
        isSending: false,
        feedback: ReminderFeedback(
          id: ++_feedbackId,
          kind: opened
              ? ReminderFeedbackKind.opened
              : ReminderFeedbackKind.openFailed,
        ),
      ),
    );
  }
}
