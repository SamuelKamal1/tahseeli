import 'package:equatable/equatable.dart';

/// What the screen should tell the user after an action.
enum ContractsFeedbackKind { created, createFailed }

class ContractsFeedback extends Equatable {
  const ContractsFeedback({required this.id, required this.kind});

  /// Grows with every feedback, so the view shows each one exactly once.
  final int id;
  final ContractsFeedbackKind kind;

  @override
  List<Object?> get props => [id, kind];
}
