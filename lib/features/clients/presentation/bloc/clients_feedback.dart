import 'package:equatable/equatable.dart';

/// What the screen should tell the user after an action, so the view can show
/// the right message in the app's language.
enum ClientsFeedbackKind { clientAdded, addFailed }

class ClientsFeedback extends Equatable {
  const ClientsFeedback({required this.id, required this.kind});

  /// Grows with every feedback, so the view shows each one exactly once.
  final int id;
  final ClientsFeedbackKind kind;

  @override
  List<Object?> get props => [id, kind];
}
