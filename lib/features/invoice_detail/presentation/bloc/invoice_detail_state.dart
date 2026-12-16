import 'package:equatable/equatable.dart';

import '../../domain/entities/invoice_detail.dart';
import 'invoice_detail_feedback.dart';

/// Where the screen is in reading its invoice.
enum InvoiceDetailStatus { loading, ready, failed }

class InvoiceDetailState extends Equatable {
  const InvoiceDetailState({
    this.status = InvoiceDetailStatus.loading,
    this.detail,
    this.today,
    this.isDeleted = false,
    this.feedback,
  });

  final InvoiceDetailStatus status;

  /// The invoice being shown. Null until the first load succeeds.
  final InvoiceDetail? detail;

  /// The day the invoice was read on, so the screen judges the due date with
  /// the same clock the bloc used.
  final DateTime? today;

  /// True once the invoice was deleted, so the screen can leave.
  final bool isDeleted;

  /// The last thing the user should hear about, shown once by the screen.
  final InvoiceDetailFeedback? feedback;

  InvoiceDetailState copyWith({
    InvoiceDetailStatus? status,
    InvoiceDetail? detail,
    DateTime? today,
    bool? isDeleted,
    InvoiceDetailFeedback? feedback,
  }) {
    return InvoiceDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      today: today ?? this.today,
      isDeleted: isDeleted ?? this.isDeleted,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [status, detail, today, isDeleted, feedback];
}
