import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/home/domain/entities/payment.dart';
import 'package:tahseeli/features/invoice_detail/domain/delete_invoice_result.dart';
import 'package:tahseeli/features/invoice_detail/domain/usecases/delete_invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';

import '../../support/fake_repositories.dart';

void main() {
  late InMemoryInvoiceRepository invoices;
  late InMemoryPaymentRepository payments;
  late DeleteInvoice deleteInvoice;
  late int invoiceId;
  late int otherInvoiceId;

  setUp(() async {
    invoices = InMemoryInvoiceRepository();
    payments = InMemoryPaymentRepository();
    deleteInvoice = DeleteInvoice(
      invoiceRepository: invoices,
      paymentRepository: payments,
    );
    final client = await InMemoryClientRepository().add(name: 'شركة مدار');
    final stored = await invoices.save(
      Invoice(
        clientId: client.id,
        amountMinor: 1200000,
        currency: Currency.egp,
        description: 'تطوير تطبيق',
        dueDate: DateTime(2026, 12, 20),
        autoReminder: true,
        createdAt: DateTime(2026, 12, 1),
      ),
    );
    invoiceId = stored.id!;
    final other = await invoices.save(
      Invoice(
        clientId: client.id,
        amountMinor: 500000,
        currency: Currency.egp,
        description: 'لوجو',
        dueDate: DateTime(2026, 12, 20),
        autoReminder: true,
        createdAt: DateTime(2026, 12, 1),
      ),
    );
    otherInvoiceId = other.id!;
  });

  test('deletes an invoice that has nothing paid against it', () async {
    final result = await deleteInvoice(invoiceId);

    expect(result, isA<InvoiceDeleted>());
    expect(invoices.items.containsKey(invoiceId), isFalse);
    expect(invoices.items.containsKey(otherInvoiceId), isTrue);
  });

  test('refuses to delete an invoice that holds a payment', () async {
    await payments.add(
      Payment(
        invoiceId: invoiceId,
        amountMinor: 200000,
        paidOn: DateTime(2026, 12, 5),
      ),
    );

    final result = await deleteInvoice(invoiceId);

    expect(result, isA<InvoiceDeleteRefused>());
    expect(
      (result as InvoiceDeleteRefused).reason,
      InvoiceDeleteRefusal.hasPayments,
    );
    expect(invoices.items.containsKey(invoiceId), isTrue);
  });

  test('a payment on another invoice does not block this one', () async {
    await payments.add(
      Payment(
        invoiceId: otherInvoiceId,
        amountMinor: 100000,
        paidOn: DateTime(2026, 12, 5),
      ),
    );

    final result = await deleteInvoice(invoiceId);

    expect(result, isA<InvoiceDeleted>());
    expect(invoices.items.containsKey(invoiceId), isFalse);
  });
}
