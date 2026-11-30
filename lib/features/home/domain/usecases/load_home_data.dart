import '../../../invoice_form/domain/repositories/client_repository.dart';
import '../../../invoice_form/domain/repositories/invoice_repository.dart';
import '../mappers/home_invoice_mapper.dart';
import '../entities/home_data.dart';
import '../entities/home_invoice.dart';
import '../repositories/payment_repository.dart';
import '../repositories/settings_repository.dart';
import '../settings_keys.dart';

/// Reads invoices, clients, payments and the saved rate, and builds the rows
/// Home draws plus this month's collected totals.
class LoadHomeData {
  const LoadHomeData({
    required this.invoiceRepository,
    required this.clientRepository,
    required this.paymentRepository,
    required this.settingsRepository,
  });

  final InvoiceRepository invoiceRepository;
  final ClientRepository clientRepository;
  final PaymentRepository paymentRepository;
  final SettingsRepository settingsRepository;

  Future<HomeData> call({required DateTime today}) async {
    final invoices = await invoiceRepository.getAll();
    final clients = await clientRepository.getAll();
    final payments = await paymentRepository.getAll();

    final names = <int, String>{
      for (final client in clients) client.id: client.name,
    };

    final paidByInvoice = <int, int>{};
    final lastPaidByInvoice = <int, DateTime>{};
    for (final payment in payments) {
      paidByInvoice.update(
        payment.invoiceId,
        (value) => value + payment.amountMinor,
        ifAbsent: () => payment.amountMinor,
      );
      final previous = lastPaidByInvoice[payment.invoiceId];
      if (previous == null || payment.paidOn.isAfter(previous)) {
        lastPaidByInvoice[payment.invoiceId] = payment.paidOn;
      }
    }

    final rows = <HomeInvoice>[
      for (final invoice in invoices)
        HomeInvoiceMapper.fromInvoice(
          invoice: invoice,
          clientName: names[invoice.clientId] ?? '',
          paidMinor: paidByInvoice[invoice.id] ?? 0,
          lastPaidOn: lastPaidByInvoice[invoice.id],
          today: today,
        ),
    ];

    final currencyByInvoice = <int, String>{
      for (final invoice in invoices) invoice.id!: invoice.currency.name,
    };
    final monthStart = DateTime(today.year, today.month);
    final nextMonthStart = DateTime(today.year, today.month + 1);
    final lastMonthStart = DateTime(today.year, today.month - 1);

    var collectedEgp = 0;
    var collectedUsd = 0;
    var lastMonthEgp = 0;
    for (final payment in payments) {
      final currency = currencyByInvoice[payment.invoiceId];
      if (currency == null) continue;
      final inThisMonth =
          !payment.paidOn.isBefore(monthStart) &&
          payment.paidOn.isBefore(nextMonthStart);
      final inLastMonth =
          !payment.paidOn.isBefore(lastMonthStart) &&
          payment.paidOn.isBefore(monthStart);
      if (inThisMonth) {
        if (currency == 'usd') {
          collectedUsd += payment.amountMinor;
        } else {
          collectedEgp += payment.amountMinor;
        }
      } else if (inLastMonth && currency != 'usd') {
        lastMonthEgp += payment.amountMinor;
      }
    }

    final savedRate = await settingsRepository.read(SettingsKeys.usdRate);

    return HomeData(
      invoices: rows,
      collectedThisMonthMinor: collectedEgp,
      collectedThisMonthUsdMinor: collectedUsd,
      lastMonthCollectedMinor: lastMonthEgp,
      egpPerUsd: savedRate == null ? null : double.tryParse(savedRate),
    );
  }
}
