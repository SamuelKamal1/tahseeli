import 'package:equatable/equatable.dart';

import '../../../../core/money/currency.dart';

/// What the screen should tell the user after an action, so the view can show
/// the right message in the app's language.
enum HomeFeedbackKind {
  paymentRecorded,
  paymentFailed,
  rateSaved,
  rateRemoved,
  rateFailed,
}

class HomeFeedback extends Equatable {
  const HomeFeedback({
    required this.id,
    required this.kind,
    this.amountMinor,
    this.currency,
    this.paymentId,
  });

  /// Grows with every feedback, so the view shows each one exactly once.
  final int id;
  final HomeFeedbackKind kind;
  final int? amountMinor;
  final Currency? currency;
  final int? paymentId;

  @override
  List<Object?> get props => [id, kind, amountMinor, currency, paymentId];
}
