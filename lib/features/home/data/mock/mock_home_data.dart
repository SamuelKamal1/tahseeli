import '../../../../core/money/currency.dart';
import '../../../../core/utils/date_only.dart';
import '../../domain/entities/home_invoice.dart';
import '../../domain/entities/invoice_status.dart';

/// Placeholder rows so Home can be reviewed before its logic exists.
///
/// Dates are relative to the day the app runs, so the screen never looks stale.
/// The logic phase deletes this file and reads the repositories instead.
abstract final class MockHomeData {
  /// Last month's collected total, so the "vs last month" badge has a baseline.
  static const lastMonthCollectedMinor = 1843200; // 18,432.00 EGP

  static List<HomeInvoice> invoices(DateTime now) {
    final today = dateOnly(now);
    return [
      HomeInvoice(
        id: 1,
        clientName: 'أحمد سامي',
        description: 'هوية بصرية',
        amountMinor: 600000,
        currency: Currency.egp,
        dueDate: today.add(const Duration(days: 3)),
        status: InvoiceStatus.dueSoon,
      ),
      HomeInvoice(
        id: 2,
        clientName: 'شركة مدار',
        description: 'تطوير تطبيق',
        amountMinor: 1200000,
        currency: Currency.egp,
        dueDate: today.subtract(const Duration(days: 14)),
        status: InvoiceStatus.overdue,
      ),
      HomeInvoice(
        id: 3,
        clientName: 'نور ستوديو',
        description: 'لوجو',
        amountMinor: 250000,
        currency: Currency.egp,
        dueDate: today.add(const Duration(days: 6)),
        status: InvoiceStatus.dueSoon,
      ),
      HomeInvoice(
        id: 7,
        clientName: 'Yara Design',
        description: 'براند كيت',
        amountMinor: 30000,
        currency: Currency.usd,
        dueDate: today.subtract(const Duration(days: 6)),
        status: InvoiceStatus.overdue,
      ),
      HomeInvoice(
        id: 4,
        clientName: 'Sarah M.',
        description: 'Website UI',
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: today.subtract(const Duration(days: 9)),
        status: InvoiceStatus.paid,
        paidOn: _paidThisMonth(today, 9),
      ),
      HomeInvoice(
        id: 5,
        clientName: 'كريم عادل',
        description: 'لاندنج بيدج',
        amountMinor: 975000,
        currency: Currency.egp,
        dueDate: today.subtract(const Duration(days: 12)),
        status: InvoiceStatus.paid,
        paidOn: _paidThisMonth(today, 12),
      ),
      HomeInvoice(
        id: 6,
        clientName: 'هلا ماركتنج',
        description: 'ريتينر شهري',
        amountMinor: 1200000,
        currency: Currency.egp,
        dueDate: today.subtract(const Duration(days: 4)),
        status: InvoiceStatus.paid,
        paidOn: _paidThisMonth(today, 4),
      ),
    ];
  }

  /// Never earlier than the first of the current month, so "this month" holds
  /// even when the app runs on the 1st or 2nd.
  static DateTime _paidThisMonth(DateTime today, int daysAgo) {
    final firstOfMonth = DateTime(today.year, today.month);
    final candidate = today.subtract(Duration(days: daysAgo));
    return candidate.isBefore(firstOfMonth) ? firstOfMonth : candidate;
  }
}
