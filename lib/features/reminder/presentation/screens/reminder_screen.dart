import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/reminder_draft.dart';
import '../../domain/entities/reminder_language.dart';
import '../../domain/entities/reminder_tone.dart';
import '../../domain/reminder_message.dart';
import 'reminder_view.dart';

/// Holds the tone, the language and the message the user is sending. The tone
/// and language write the message; the user can change its words, and the
/// message goes out as it reads on screen.
class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key, required this.draft, required this.onSend});

  final ReminderDraft draft;

  /// Called with the message the user is looking at.
  final ValueChanged<String> onSend;

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _controller = TextEditingController();
  ReminderTone _tone = ReminderTone.neutral;
  ReminderLanguage? _language;
  bool _isEditing = false;
  bool _isEdited = false;
  bool _isReady = false;

  ReminderLanguage get _messageLanguage =>
      _language ??
      (AppStrings.of(context).isArabic
          ? ReminderLanguage.arabic
          : ReminderLanguage.english);

  /// The message the tone and language write, before any edit.
  String get _writtenMessage => ReminderMessage.of(
    draft: widget.draft,
    tone: _tone,
    language: _messageLanguage,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _language ??= _messageLanguage;
    if (!_isReady) {
      // The reminder starts in the language the app is running in.
      _controller.text = _writtenMessage;
      _isReady = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Another tone or language writes the message again, which is what those
  /// controls promise, so an earlier edit is replaced.
  void _changeTone(ReminderTone tone) {
    setState(() {
      _tone = tone;
      _isEditing = false;
      _isEdited = false;
      _controller.text = _writtenMessage;
    });
  }

  void _changeLanguage(ReminderLanguage language) {
    setState(() {
      _language = language;
      _isEditing = false;
      _isEdited = false;
      _controller.text = _writtenMessage;
    });
  }

  void _restore() {
    setState(() {
      _isEditing = false;
      _isEdited = false;
      _controller.text = _writtenMessage;
    });
  }

  void _startEditing() => setState(() => _isEditing = true);

  void _stopEditing() => setState(() => _isEditing = false);

  void _onTextChanged(String value) {
    final isEdited = value.trim() != _writtenMessage.trim();
    if (isEdited != _isEdited) setState(() => _isEdited = isEdited);
  }

  void _send() {
    final message = _controller.text.trim();
    if (message.isEmpty) return;
    widget.onSend(message);
  }

  @override
  Widget build(BuildContext context) {
    return ReminderView(
      tone: _tone,
      language: _messageLanguage,
      controller: _controller,
      sentAt: DateTime.now(),
      isEditing: _isEditing,
      isEdited: _isEdited,
      onBack: () => Navigator.of(context).pop(),
      onToneChanged: _changeTone,
      onLanguageChanged: _changeLanguage,
      onTapBubble: _startEditing,
      onTextChanged: _onTextChanged,
      onEditDone: _stopEditing,
      onRestore: _restore,
      onSend: _controller.text.trim().isEmpty ? null : _send,
    );
  }
}
