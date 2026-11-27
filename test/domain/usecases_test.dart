import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/currency.dart';
import 'package:tahseeli/features/invoice_form/domain/entities/invoice.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/add_client.dart';
import 'package:tahseeli/features/invoice_form/domain/usecases/save_invoice.dart';

import '../support/fake_repositories.dart';

Invoice invoice({int amount = 5000}) => Invoice(
  clientId: 1,
  amountMinor: amount,
  currency: Currency.egp,
  description: '',
  dueDate: DateTime(2026, 12, 1),
  autoReminder: true,
  createdAt: DateTime(2026, 11, 27),
);

void main() {
  group('SaveInvoice', () {
    test('stores a valid invoice and returns it with an id', () async {
      final repo = InMemoryInvoiceRepository();
      final saved = await SaveInvoice(repo)(invoice());
      expect(saved.id, isNotNull);
      expect(repo.items[saved.id], saved);
    });

    test('rejects a non-positive amount', () {
      final useCase = SaveInvoice(InMemoryInvoiceRepository());
      expect(() => useCase(invoice(amount: 0)), throwsArgumentError);
    });
  });

  group('AddClient', () {
    test('trims the name and normalizes the number', () async {
      final repo = InMemoryClientRepository();
      final client = await AddClient(repo)(
        name: '  Sara  ',
        whatsapp: '+20 100 000 0001',
      );
      expect(client.name, 'Sara');
      expect(client.whatsapp, '+201000000001');
    });

    test('allows a missing number', () async {
      final client = await AddClient(InMemoryClientRepository())(name: 'Sara');
      expect(client.whatsapp, isNull);
    });

    test('rejects an empty name or a bad number', () {
      final useCase = AddClient(InMemoryClientRepository());
      expect(() => useCase(name: '  '), throwsArgumentError);
      expect(() => useCase(name: 'Sara', whatsapp: '12'), throwsArgumentError);
    });
  });
}
