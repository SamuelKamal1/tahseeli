import 'package:equatable/equatable.dart';

/// What the screen should tell the user after sending, so the view can show
/// the right message in the app's language.
enum ReminderFeedbackKind { opened, openFailed }

class ReminderFeedback extends Equatable {
  const ReminderFeedback({required this.id, required this.kind});

  /// Grows with every feedback, so the view shows each one exactly once.
  final int id;
  final ReminderFeedbackKind kind;

  @override
  List<Object?> get props => [id, kind];
}
