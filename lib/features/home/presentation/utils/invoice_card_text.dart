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
    switch (invoice.status) {
      case InvoiceStatus.dueSoon:
      case InvoiceStatus.overdue:
        final due = AppDateFormatter.short(invoice.dueDate, language);
        return '${invoice.description} · ${strings.dueOn(due)}';
      case InvoiceStatus.paid:
        final paidOn = invoice.paidOn;
        if (paidOn == null) return invoice.description;
        final paid = AppDateFormatter.short(paidOn, language);
        return '${invoice.description} · ${strings.paidOn(paid)}';
    }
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
