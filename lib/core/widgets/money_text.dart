import 'package:material_ui/material_ui.dart';

import '../money/currency.dart';
import '../money/money_formatter.dart';

/// An amount with its currency, in the order the design reads it: "8,500 ج.م"
/// in Arabic, "EGP 8,500" in English, "$450" in both. Laid out left to right so
/// the number never jumps to the other side of the label.
class MoneyText extends StatelessWidget {
  const MoneyText({
    super.key,
    required this.minorUnits,
    required this.currency,
    required this.style,
    this.approximate = false,
  });

  final int minorUnits;
  final Currency currency;
  final TextStyle style;

  /// Marks a converted figure with "≈" so it never reads as an exact amount.
  final bool approximate;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final number = MoneyFormatter.amount(minorUnits);
    final amount = switch (currency) {
      Currency.usd => '\$$number',
      Currency.egp => isArabic ? '$number ج.م' : 'EGP $number',
    };
    final text = approximate ? '≈ $amount' : amount;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(text, style: style, maxLines: 1),
    );
  }
}
