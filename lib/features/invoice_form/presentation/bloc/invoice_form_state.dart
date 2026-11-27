part of 'invoice_form_bloc.dart';

enum InvoiceFormStatus {
  loading,
  ready,
  saving,
  saved,
  saveFailed,
  clientAddFailed,
  loadFailed,
}

class InvoiceFormState extends Equatable {
  const InvoiceFormState({
    required this.dueDate,
    this.status = InvoiceFormStatus.loading,
    this.clients = const [],
    this.selectedClient,
    this.amountText = '',
    this.currency = Currency.egp,
    this.description = '',
    this.autoReminder = true,
    this.showErrors = false,
    this.invoiceId,
    this.createdAt,
    this.savedInvoice,
    this.formVersion = 0,
  });

  final InvoiceFormStatus status;
  final List<Client> clients;
  final Client? selectedClient;
  final String amountText;
  final Currency currency;
  final String description;
  final DateTime dueDate;
  final bool autoReminder;

  /// Errors are only shown after the first submit attempt.
  final bool showErrors;

  /// Set in edit mode.
  final int? invoiceId;
  final DateTime? createdAt;
  final Invoice? savedInvoice;

  /// Bumped on reset so text fields rebuild with fresh controllers.
  final int formVersion;

  bool get isEditing => invoiceId != null;

  bool get isFormVisible =>
      status != InvoiceFormStatus.loading &&
      status != InvoiceFormStatus.loadFailed;

  bool get isSaving => status == InvoiceFormStatus.saving;

  InvoiceFormErrors get errors => InvoiceFormValidator.validate(
    client: selectedClient,
    amountText: amountText,
  );

  /// Errors to display: empty until the user has tried to save.
  InvoiceFormErrors get visibleErrors =>
      showErrors ? errors : const InvoiceFormErrors();

  InvoiceFormState copyWith({
    InvoiceFormStatus? status,
    List<Client>? clients,
    Client? selectedClient,
    String? amountText,
    Currency? currency,
    String? description,
    DateTime? dueDate,
    bool? autoReminder,
    bool? showErrors,
    int? invoiceId,
    DateTime? createdAt,
    Invoice? savedInvoice,
    int? formVersion,
  }) {
    return InvoiceFormState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      selectedClient: selectedClient ?? this.selectedClient,
      amountText: amountText ?? this.amountText,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      autoReminder: autoReminder ?? this.autoReminder,
      showErrors: showErrors ?? this.showErrors,
      invoiceId: invoiceId ?? this.invoiceId,
      createdAt: createdAt ?? this.createdAt,
      savedInvoice: savedInvoice ?? this.savedInvoice,
      formVersion: formVersion ?? this.formVersion,
    );
  }

  @override
  List<Object?> get props => [
    status,
    clients,
    selectedClient,
    amountText,
    currency,
    description,
    dueDate,
    autoReminder,
    showErrors,
    invoiceId,
    createdAt,
    savedInvoice,
    formVersion,
  ];
}
