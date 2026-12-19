import '../../../../core/money/currency.dart';
import '../../domain/entities/contract_status.dart';
import '../../domain/entities/contract_summary.dart';
import '../../domain/entities/contract_term.dart';

/// Sample contracts and clauses so the screens can be reviewed before anything
/// is saved. Removed when the contracts logic lands.
abstract final class DemoContracts {
  /// The client the new-contract form opens with.
  static const clientName = 'شركة مدار';

  static const contracts = <ContractSummary>[
    ContractSummary(
      id: 1,
      clientName: 'شركة مدار',
      title: 'تصميم هوية بصرية',
      amountMinor: 1200000,
      currency: Currency.egp,
      status: ContractStatus.draft,
    ),
    ContractSummary(
      id: 2,
      clientName: 'أحمد سامي',
      title: 'تطوير تطبيق حجز',
      amountMinor: 80000,
      currency: Currency.usd,
      status: ContractStatus.sent,
    ),
    ContractSummary(
      id: 3,
      clientName: 'سارة عبد الله',
      title: 'كتابة محتوى الموقع',
      amountMinor: 350000,
      currency: Currency.egp,
      status: ContractStatus.signed,
    ),
  ];

  static const terms = <ContractTerm>[
    ContractTerm(
      id: 'payment-15-days',
      textAr: 'يتم الدفع خلال 15 يوم من تسليم العمل',
      textEn: 'Payment is due within 15 days of delivery',
    ),
    ContractTerm(
      id: 'upfront-50',
      textAr: 'دفعة مقدمة 50% قبل بدء العمل',
      textEn: '50% is paid upfront before the work starts',
    ),
    ContractTerm(
      id: 'revisions-3',
      textAr: 'التعديلات تشمل 3 جولات، وأي تعديل إضافي بيتسعّر لوحده',
      textEn:
          'Revisions cover 3 rounds, and any extra round is priced on its own',
    ),
    ContractTerm(
      id: 'late-payment-pause',
      textAr: 'في حالة التأخير عن الدفع، يتم إيقاف العمل لحين السداد',
      textEn: 'If payment is late, the work pauses until it is settled',
    ),
    ContractTerm(
      id: 'ownership-after-payment',
      textAr: 'حقوق الملكية تنتقل للعميل بعد سداد كامل المبلغ',
      textEn: 'Ownership passes to the client once the full amount is paid',
    ),
  ];
}
