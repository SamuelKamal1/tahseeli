import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/utils/date_only.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

import 'fake_repositories.dart';

/// Fills the fakes with the sample business the Home tests expect: two EGP
/// invoices due soon, one partially paid EGP invoice that is overdue, one USD
/// invoice overdue, three settled invoices this month and one last month.
Future<void> seedHome({
  required InMemoryClientRepository clients,
  required InMemoryInvoiceRepository invoices,
  required InMemoryPaymentRepository payments,
  required DateTime today,
}) async {
  final day = dateOnly(today);
  final firstOfMonth = DateTime(day.year, day.month);

  final ids = <String, int>{};
  // Every seeded client has a WhatsApp number, so the reminder action has
  // somewhere to go.
  var number = 0;
  for (final name in [
    'أحمد سامي',
    'شركة مدار',
    'نور ستوديو',
    'Yara Design',
    'Sarah M.',
    'كريم عادل',
    'هلا ماركتنج',
  ]) {
    ids[name] = (await clients.add(
      name: name,
      whatsapp: '+2010000000${++number}',
    )).id;
  }

  Invoice invoice({
    required int id,
    required int clientId,
    required int amountMinor,
    required Currency currency,
    required DateTime dueDate,
  }) {
    return Invoice(
      id: id,
      clientId: clientId,
      amountMinor: amountMinor,
      currency: currency,
      description: 'Work',
      dueDate: dueDate,
      autoReminder: true,
      createdAt: day,
    );
  }

  invoices.items
    ..clear()
    ..addAll({
      1: invoice(
        id: 1,
        clientId: ids['أحمد سامي']!,
        amountMinor: 600000,
        currency: Currency.egp,
        dueDate: day.add(const Duration(days: 3)),
      ),
      2: invoice(
        id: 2,
        clientId: ids['شركة مدار']!,
        amountMinor: 1200000,
        currency: Currency.egp,
        dueDate: day.subtract(const Duration(days: 14)),
      ),
      3: invoice(
        id: 3,
        clientId: ids['نور ستوديو']!,
        amountMinor: 250000,
        currency: Currency.egp,
        dueDate: day.add(const Duration(days: 6)),
      ),
      4: invoice(
        id: 4,
        clientId: ids['Yara Design']!,
        amountMinor: 30000,
        currency: Currency.usd,
        dueDate: day.subtract(const Duration(days: 6)),
      ),
      5: invoice(
        id: 5,
        clientId: ids['Sarah M.']!,
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: day.subtract(const Duration(days: 9)),
      ),
      6: invoice(
        id: 6,
        clientId: ids['كريم عادل']!,
        amountMinor: 975000,
        currency: Currency.egp,
        dueDate: day.subtract(const Duration(days: 12)),
      ),
      7: invoice(
        id: 7,
        clientId: ids['هلا ماركتنج']!,
        amountMinor: 1200000,
        currency: Currency.egp,
        dueDate: day.subtract(const Duration(days: 4)),
      ),
      // Last month's invoice, settled last month, so the change badge compares
      // against something.
      8: invoice(
        id: 8,
        clientId: ids['هلا ماركتنج']!,
        amountMinor: 1843200,
        currency: Currency.egp,
        dueDate: DateTime(day.year, day.month - 1, 20),
      ),
    });

  /// Never earlier than the first of this month, so "this month" holds even
  /// when the app runs on the 1st or 2nd.
  DateTime thisMonth(int daysAgo) {
    final candidate = day.subtract(Duration(days: daysAgo));
    return candidate.isBefore(firstOfMonth) ? firstOfMonth : candidate;
  }

  Payment payment(int id, int invoiceId, int amountMinor, DateTime paidOn) {
    return Payment(
      id: id,
      invoiceId: invoiceId,
      amountMinor: amountMinor,
      paidOn: paidOn,
    );
  }

  payments.items
    ..clear()
    ..addAll([
      // 4,000 of the 12,000 already paid, so it shows as a partial payment.
      payment(1, 2, 400000, thisMonth(3)),
      payment(2, 5, 45000, thisMonth(9)),
      payment(3, 6, 975000, thisMonth(12)),
      payment(4, 7, 1200000, thisMonth(4)),
      payment(5, 8, 1843200, DateTime(day.year, day.month - 1, 15)),
    ]);
}
