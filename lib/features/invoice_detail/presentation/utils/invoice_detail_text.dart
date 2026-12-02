import '../../../../core/l10n/app_strings.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/text_isolation.dart';
import '../../../home/domain/entities/invoice_status.dart';
import '../../domain/entities/invoice_detail.dart';
import '../../domain/entities/payment_record.dart';

/// Writes the variable texts on the invoice detail screen: the status pill, the
/// two lines around the big amount, the client subtitle and a payment's label.
abstract final class InvoiceDetailText {
  static String statusLabel(
    InvoiceDetail detail,
    AppStrings strings, {
    required DateTime today,
  }) {
    return switch (detail.statusOn(today)) {
      InvoiceStatus.dueSoon => strings.filterDueSoon,
      InvoiceStatus.overdue => strings.overdueForDays(
        detail.daysOverdueOn(today),
      ),
      InvoiceStatus.paid => strings.filterPaid,
    };
  }

  /// "المتبقي من أصل 12,000 ج.م", or "مدفوعة بالكامل" once nothing is left.
  static String heroLabel(InvoiceDetail detail, AppStrings strings) {
    if (detail.isPaid) return strings.paidInFull;
    return strings.remainingOf(_money(detail.amountMinor, detail, strings));
  }

  /// "اتدفع 5,000 ج.م (42%)".
  static String heroCaption(InvoiceDetail detail, AppStrings strings) {
    return strings.paidWithPercent(
      _money(detail.paidMinor, detail, strings),
      isolate('${detail.paidPercent}%'),
    );
  }

  /// "يستحق 15 نوفمبر", or the day it was paid once settled.
  static String clientSubtitle(InvoiceDetail detail, AppStrings strings) {
    final language = strings.locale.languageCode;
    if (detail.isPaid) {
      final paid = AppDateFormatter.short(
        detail.paidOn ?? detail.dueDate,
        language,
      );
      return strings.paidOn(paid);
    }
    return strings.dueOn(AppDateFormatter.short(detail.dueDate, language));
  }

  /// "دفعة · InstaPay", or just "دفعة" when the method is unknown.
  static String paymentLabel(PaymentRecord payment, AppStrings strings) {
    final method = payment.method;
    if (method == null) return strings.payment;
    return '${strings.payment} · ${isolate(method)}';
  }

  /// The amount kept whole, so the currency stays on the side MoneyText puts
  /// it on and the percentage keeps its sign.
  static String _money(
    int minorUnits,
    InvoiceDetail detail,
    AppStrings strings,
  ) {
    final label = MoneyFormatter.label(
      minorUnits,
      detail.currency,
      isArabic: strings.isArabic,
    );
    return isolate('\u200E$label');
  }
}
