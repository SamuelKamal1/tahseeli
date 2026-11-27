import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/app/tahseeli_app.dart';

void main() {
  testWidgets('invoice form shows validation errors on empty save', (tester) async {
    await tester.pumpWidget(const TahseeliApp());
    await tester.pumpAndSettle();
    expect(find.text('فاتورة جديدة'), findsOneWidget);
    await tester.tap(find.text('حفظ الفاتورة'));
    await tester.pumpAndSettle();
    expect(find.text('المبلغ مطلوب'), findsOneWidget);
    expect(find.text('اختار العميل'), findsOneWidget);
  });
}
