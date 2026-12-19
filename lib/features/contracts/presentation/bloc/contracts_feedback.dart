import 'package:equatable/equatable.dart';

/// What the screen should tell the user after an action.
enum ContractsFeedbackKind {
  created,
  createFailed,
  invoiceCreated,
  invoiceFailed,
}

class ContractsFeedback extends Equatable {
  const ContractsFeedback({
    required this.id,
    required this.kind,
    this.createdId,
  });

  /// Grows with every feedback, so the view shows each one exactly once.
  final int id;
  final ContractsFeedbackKind kind;

  /// The id of the contract this feedback is about, set when one was created.
  final int? createdId;

  @override
  List<Object?> get props => [id, kind, createdId];
}
