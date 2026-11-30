import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/core/theme/app_colors.dart';
import 'package:tahseeli/core/widgets/app_snack_bar.dart';

void main() {
  Future<void> pumpWithButton(
    WidgetTester tester, {
    required bool isError,
    VoidCallback? onAction,
    String? actionLabel,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => AppSnackBar.show(
                  context,
                  message: 'تم تسجيل دفعة',
                  isError: isError,
                  actionLabel: actionLabel,
                  onAction: onAction,
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  Color colorOf(WidgetTester tester) {
    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(AppSnackBar),
            matching: find.byType(Container),
          )
          .first,
    );
    return (container.decoration! as BoxDecoration).color!;
  }

  testWidgets('a success bar is dark with a green action', (tester) async {
    var undone = false;
    await pumpWithButton(
      tester,
      isError: false,
      actionLabel: 'تراجع',
      onAction: () => undone = true,
    );

    expect(find.text('تم تسجيل دفعة'), findsOneWidget);
    expect(colorOf(tester), AppColors.foreground);

    final action = tester.widget<Text>(find.text('تراجع'));
    expect(action.style?.color, AppColors.secondary);

    await tester.tap(find.text('تراجع'));
    expect(undone, isTrue);
  });

  testWidgets('an error bar is red', (tester) async {
    await pumpWithButton(tester, isError: true);

    expect(find.text('تم تسجيل دفعة'), findsOneWidget);
    expect(colorOf(tester), AppColors.destructive);
    expect(find.text('تراجع'), findsNothing);
  });
}
