import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../bloc/reminder_feedback.dart';
import '../bloc/reminder_state.dart';
import 'reminder_view.dart';

/// Reads the state from [ReminderBloc], keeps the message field in step with
/// it and shows its messages.
class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _controller = TextEditingController();
  bool _isEditing = false;
  bool _isReady = false;
  int? _shownFeedbackId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isReady) {
      _controller.text = context.read<ReminderBloc>().state.message;
      _isReady = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Keeps the field showing the bloc's message, and copies the message when
  /// WhatsApp could not be opened so the user is not left with nothing.
  void _onStateChanged(BuildContext context, ReminderState state) {
    if (_controller.text != state.message) {
      _controller.text = state.message;
      _controller.selection = TextSelection.collapsed(
        offset: state.message.length,
      );
    }

    final feedback = state.feedback;
    if (feedback == null || feedback.id == _shownFeedbackId) return;
    _shownFeedbackId = feedback.id;
    if (feedback.kind == ReminderFeedbackKind.openFailed) {
      Clipboard.setData(ClipboardData(text: state.message));
      AppSnackBar.show(
        context,
        message: AppStrings.of(context).reminderOpenFailed,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReminderBloc>();
    return BlocConsumer<ReminderBloc, ReminderState>(
      listenWhen: (previous, current) =>
          previous.message != current.message ||
          previous.feedback?.id != current.feedback?.id,
      listener: _onStateChanged,
      builder: (context, state) {
        return ReminderView(
          tone: state.tone,
          language: state.language,
          controller: _controller,
          sentAt: DateTime.now(),
          isEditing: _isEditing,
          isEdited: state.isEdited,
          onBack: () => Navigator.of(context).pop(),
          onToneChanged: (tone) {
            setState(() => _isEditing = false);
            bloc.add(ReminderToneChanged(tone));
          },
          onLanguageChanged: (language) {
            setState(() => _isEditing = false);
            bloc.add(ReminderLanguageChanged(language));
          },
          onTapBubble: () => setState(() => _isEditing = true),
          onTextChanged: (message) => bloc.add(ReminderMessageChanged(message)),
          onEditDone: () => setState(() => _isEditing = false),
          onRestore: () {
            setState(() => _isEditing = false);
            bloc.add(const ReminderRestoreRequested());
          },
          onSend: state.canSend
              ? () => bloc.add(const ReminderSendRequested())
              : null,
        );
      },
    );
  }
}
