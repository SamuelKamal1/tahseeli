import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/home/domain/entities/home_invoice.dart';
import 'package:tahseeli/features/home/domain/entities/invoice_status.dart';
import 'package:tahseeli/features/home/presentation/utils/invoice_card_text.dart';

void main() {
  final strings = AppStrings(const Locale('ar'));
  final today = DateTime(2026, 11, 27);

  HomeInvoice invoice({
    required String description,
    InvoiceStatus status = InvoiceStatus.overdue,
    DateTime? paidOn,
  }) {
    return HomeInvoice(
      id: 1042,
      clientName: 'شركة مدار',
      description: description,
      amountMinor: 1200000,
      currency: Currency.egp,
      dueDate: DateTime(2026, 11, 15),
      status: status,
      paidOn: paidOn,
    );
  }

  test('writes the description and the date together', () {
    expect(
      InvoiceCardText.subtitle(
        invoice(description: 'تطوير تطبيق'),
        strings,
        today: today,
      ),
      'تطوير تطبيق · يستحق 15 نوف',
    );
  });

  test('leaves no separator when there is no description', () {
    expect(
      InvoiceCardText.subtitle(invoice(description: ''), strings, today: today),
      'يستحق 15 نوف',
    );
    expect(
      InvoiceCardText.subtitle(
        invoice(description: '   '),
        strings,
        today: today,
      ),
      'يستحق 15 نوف',
    );
  });

  test('a settled invoice with no description keeps just the paid date', () {
    expect(
      InvoiceCardText.subtitle(
        invoice(
          description: '',
          status: InvoiceStatus.paid,
          paidOn: DateTime(2026, 11, 19),
        ),
        strings,
        today: today,
      ),
      'دُفع 19 نوف',
    );
  });
}
