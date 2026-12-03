import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/home_invoice.dart';
import '../../domain/entities/invoice_status.dart';

/// Writes the two variable texts on an invoice row: the line under the client
/// name and the status badge.
abstract final class InvoiceCardText {
  /// "تصميم هوية بصرية · يستحق 30 نوفمبر" / "Website UI · paid Nov 20".
  static String subtitle(
    HomeInvoice invoice,
    AppStrings strings, {
    required DateTime today,
  }) {
    final language = strings.locale.languageCode;
    final description = invoice.description.trim();
    final date = switch (invoice.status) {
      InvoiceStatus.dueSoon || InvoiceStatus.overdue => strings.dueOn(
        AppDateFormatter.short(invoice.dueDate, language),
      ),
      InvoiceStatus.paid => switch (invoice.paidOn) {
        final paidOn? => strings.paidOn(
          AppDateFormatter.short(paidOn, language),
        ),
        null => '',
      },
    };
    if (description.isEmpty) return date;
    if (date.isEmpty) return description;
    return '$description · $date';
  }

  static String statusLabel(
    HomeInvoice invoice,
    AppStrings strings, {
    required DateTime today,
  }) {
    return switch (invoice.status) {
      InvoiceStatus.dueSoon => strings.filterDueSoon,
      InvoiceStatus.overdue => strings.overdueForDays(
        invoice.daysOverdue(today),
      ),
      InvoiceStatus.paid => strings.filterPaid,
    };
  }
}
