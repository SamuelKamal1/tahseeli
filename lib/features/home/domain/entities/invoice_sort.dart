/// How the Home invoice list is ordered.
enum InvoiceSort {
  /// Unpaid first (most overdue at the top), then by due date, paid last.
  urgency,
  amount,
  clientName,
}
