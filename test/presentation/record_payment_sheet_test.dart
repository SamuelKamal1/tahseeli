import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/theme/app_theme.dart';
import 'package:tahseeli/features/home/domain/entities/payment_draft.dart';
import 'package:tahseeli/features/home/presentation/widgets/record_payment_sheet.dart';

void main() {
  final today = DateTime(2026, 11, 27);

  Widget app(void Function(PaymentDraft?) onResult) {
    return MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async {
                onResult(
                  await RecordPaymentSheet.show(
                    context,
                    clientName: 'شركة مدار',
                    amountMinor: 1200000,
                    currency: Currency.egp,
                    remainingMinor: 700000,
                    today: today,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('returns the amount the user confirmed for today', (
    tester,
  ) async {
    PaymentDraft? draft;
    await tester.pumpWidget(app((result) => draft = result));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تأكيد الدفع'));
    await tester.pumpAndSettle();

    expect(draft, isNotNull);
    expect(draft!.amountMinor, 700000);
    expect(draft?.paidOn, today);
  });

  testWidgets('keeps the day the user picks', (tester) async {
    PaymentDraft? draft;
    await tester.pumpWidget(app((result) => draft = result));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('اليوم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('تأكيد الدفع'));
    await tester.pumpAndSettle();

    expect(draft, isNotNull);
    expect(draft?.paidOn, DateTime(2026, 11, 15));
  });
}
