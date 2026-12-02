import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/clients/domain/usecases/load_clients.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

import '../../support/fake_repositories.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  Invoice invoice({
    required int id,
    required int clientId,
    required int amountMinor,
    Currency currency = Currency.egp,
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
      createdAt: today,
    );
  }

  test('a client with no invoices owes nothing', () async {
    final clients = InMemoryClientRepository();
    final id = (await clients.add(name: 'منى حسن')).id;
    final load = LoadClients(
      clientRepository: clients,
      invoiceRepository: InMemoryInvoiceRepository(),
      paymentRepository: InMemoryPaymentRepository(),
    );

    final rows = await load(today: today);

    expect(rows, hasLength(1));
    expect(rows.single.id, id);
    expect(rows.single.openInvoiceCount, 0);
    expect(rows.single.hasOverdue, isFalse);
    expect(rows.single.hasOutstanding, isFalse);
    expect(rows.single.outstandingEgpMinor, 0);
  });

  test(
    'open invoices are counted and their remaining amounts summed',
    () async {
      final clients = InMemoryClientRepository();
      final id = (await clients.add(name: 'أحمد سامي')).id;
      final invoices = InMemoryInvoiceRepository();
      final payments = InMemoryPaymentRepository();
      invoices.items
        ..[1] = invoice(
          id: 1,
          clientId: id,
          amountMinor: 600000,
          dueDate: today.add(const Duration(days: 3)),
        )
        ..[2] = invoice(
          id: 2,
          clientId: id,
          amountMinor: 200000,
          dueDate: today.add(const Duration(days: 9)),
        );
      await payments.add(
        Payment(invoiceId: 2, amountMinor: 50000, paidOn: today),
      );

      final rows = await LoadClients(
        clientRepository: clients,
        invoiceRepository: invoices,
        paymentRepository: payments,
      )(today: today);

      expect(rows.single.openInvoiceCount, 2);
      // 6,000 plus the 1,500 left on the second invoice.
      expect(rows.single.outstandingEgpMinor, 750000);
      expect(rows.single.hasOverdue, isFalse);
    },
  );

  test('dollars are kept apart from pounds', () async {
    final clients = InMemoryClientRepository();
    final id = (await clients.add(name: 'Yara Design')).id;
    final invoices = InMemoryInvoiceRepository();
    invoices.items
      ..[1] = invoice(
        id: 1,
        clientId: id,
        amountMinor: 250000,
        dueDate: today.add(const Duration(days: 2)),
      )
      ..[2] = invoice(
        id: 2,
        clientId: id,
        amountMinor: 15000,
        currency: Currency.usd,
        dueDate: today.add(const Duration(days: 4)),
      );

    final rows = await LoadClients(
      clientRepository: clients,
      invoiceRepository: invoices,
      paymentRepository: InMemoryPaymentRepository(),
    )(today: today);

    expect(rows.single.outstandingEgpMinor, 250000);
    expect(rows.single.outstandingUsdMinor, 15000);
    expect(rows.single.hasOutstanding, isTrue);
  });

  test('a settled or overpaid invoice is not a due', () async {
    final clients = InMemoryClientRepository();
    final id = (await clients.add(name: 'Sarah M.')).id;
    final invoices = InMemoryInvoiceRepository();
    final payments = InMemoryPaymentRepository();
    invoices.items
      ..[1] = invoice(
        id: 1,
        clientId: id,
        amountMinor: 45000,
        currency: Currency.usd,
        dueDate: today.subtract(const Duration(days: 9)),
      )
      ..[2] = invoice(id: 2, clientId: id, amountMinor: 100000, dueDate: today);
    await payments.add(
      Payment(invoiceId: 1, amountMinor: 45000, paidOn: today),
    );
    await payments.add(
      Payment(invoiceId: 2, amountMinor: 120000, paidOn: today),
    );

    final rows = await LoadClients(
      clientRepository: clients,
      invoiceRepository: invoices,
      paymentRepository: payments,
    )(today: today);

    expect(rows.single.openInvoiceCount, 0);
    expect(rows.single.hasOutstanding, isFalse);
    expect(rows.single.hasOverdue, isFalse);
  });

  test(
    'overdue means the due date is before today, not today itself',
    () async {
      final clients = InMemoryClientRepository();
      final dueToday = (await clients.add(name: 'عميل اليوم')).id;
      final dueYesterday = (await clients.add(name: 'عميل أمس')).id;
      final invoices = InMemoryInvoiceRepository();
      invoices.items
        ..[1] = invoice(
          id: 1,
          clientId: dueToday,
          amountMinor: 100000,
          dueDate: today,
        )
        ..[2] = invoice(
          id: 2,
          clientId: dueYesterday,
          amountMinor: 100000,
          dueDate: today.subtract(const Duration(days: 1)),
        );

      final rows = await LoadClients(
        clientRepository: clients,
        invoiceRepository: invoices,
        paymentRepository: InMemoryPaymentRepository(),
      )(today: today);

      expect(rows.first.hasOverdue, isFalse);
      expect(rows.last.hasOverdue, isTrue);
    },
  );

  test('an invoice whose client is gone does not break the load', () async {
    final clients = InMemoryClientRepository();
    await clients.add(name: 'أحمد سامي');
    final invoices = InMemoryInvoiceRepository();
    invoices.items[9] = invoice(
      id: 9,
      clientId: 999,
      amountMinor: 500000,
      dueDate: today,
    );

    final rows = await LoadClients(
      clientRepository: clients,
      invoiceRepository: invoices,
      paymentRepository: InMemoryPaymentRepository(),
    )(today: today);

    expect(rows, hasLength(1));
    expect(rows.single.outstandingEgpMinor, 0);
  });
}
