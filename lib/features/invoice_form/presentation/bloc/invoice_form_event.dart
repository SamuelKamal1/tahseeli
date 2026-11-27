part of 'invoice_form_bloc.dart';

sealed class InvoiceFormEvent extends Equatable {
  const InvoiceFormEvent();

  @override
  List<Object?> get props => [];
}

/// Loads clients, and the invoice when [invoiceId] is set (edit mode).
final class InvoiceFormStarted extends InvoiceFormEvent {
  const InvoiceFormStarted({this.invoiceId});

  final int? invoiceId;

  @override
  List<Object?> get props => [invoiceId];
}

final class InvoiceFormClientSelected extends InvoiceFormEvent {
  const InvoiceFormClientSelected(this.client);

  final Client client;

  @override
  List<Object?> get props => [client];
}

final class InvoiceFormClientAdded extends InvoiceFormEvent {
  const InvoiceFormClientAdded({required this.name, this.whatsapp});

  final String name;
  final String? whatsapp;

  @override
  List<Object?> get props => [name, whatsapp];
}

final class InvoiceFormAmountChanged extends InvoiceFormEvent {
  const InvoiceFormAmountChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class InvoiceFormCurrencyChanged extends InvoiceFormEvent {
  const InvoiceFormCurrencyChanged(this.currency);

  final Currency currency;

  @override
  List<Object?> get props => [currency];
}

final class InvoiceFormDescriptionChanged extends InvoiceFormEvent {
  const InvoiceFormDescriptionChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class InvoiceFormDueDateChanged extends InvoiceFormEvent {
  const InvoiceFormDueDateChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class InvoiceFormAutoReminderChanged extends InvoiceFormEvent {
  const InvoiceFormAutoReminderChanged({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class InvoiceFormSubmitted extends InvoiceFormEvent {
  const InvoiceFormSubmitted();
}

/// Clears the form for another new invoice, keeping the loaded clients.
final class InvoiceFormReset extends InvoiceFormEvent {
  const InvoiceFormReset();
}
