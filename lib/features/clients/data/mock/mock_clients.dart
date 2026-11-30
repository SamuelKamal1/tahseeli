import '../../../../core/money/currency.dart';
import '../../domain/entities/client_summary.dart';

/// Sample clients for the UI phase. Removed when the clients logic lands.
List<ClientSummary> mockClients() => const [
  ClientSummary(
    id: 1,
    name: 'أحمد سامي',
    openInvoiceCount: 2,
    hasOverdue: false,
    outstandingMinor: 600000,
  ),
  ClientSummary(
    id: 2,
    name: 'شركة مدار',
    openInvoiceCount: 3,
    hasOverdue: true,
    outstandingMinor: 1200000,
  ),
  ClientSummary(
    id: 3,
    name: 'Sarah M.',
    openInvoiceCount: 0,
    hasOverdue: false,
    outstandingMinor: 0,
  ),
  ClientSummary(
    id: 4,
    name: 'خالد عمر',
    openInvoiceCount: 1,
    hasOverdue: false,
    outstandingMinor: 250000,
  ),
  ClientSummary(
    id: 5,
    name: 'Yara Design',
    openInvoiceCount: 0,
    hasOverdue: false,
    outstandingMinor: 0,
    currency: Currency.usd,
  ),
  ClientSummary(
    id: 6,
    name: 'نور ستوديو',
    openInvoiceCount: 0,
    hasOverdue: false,
    outstandingMinor: 0,
  ),
  ClientSummary(
    id: 7,
    name: 'كريم عادل',
    openInvoiceCount: 0,
    hasOverdue: false,
    outstandingMinor: 0,
  ),
  ClientSummary(
    id: 8,
    name: 'هلا ماركتنج',
    openInvoiceCount: 0,
    hasOverdue: false,
    outstandingMinor: 0,
  ),
];
