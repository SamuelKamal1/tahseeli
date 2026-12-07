import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tahseeli/core/l10n/app_strings.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/core/theme/app_theme.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_draft.dart';
import 'package:tahseeli/features/reminder/presentation/screens/reminder_screen.dart';

void main() {
  final draft = ReminderDraft(
    clientName: 'أحمد سامي',
    description: 'تصميم الهوية البصرية',
    amountMinor: 600000,
    currency: Currency.egp,
    dueDate: DateTime(2026, 11, 30),
  );

  Future<List<String>> pumpReminder(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
  }) async {
    final sent = <String>[];
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: [
          AppStrings.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: ReminderScreen(draft: draft, onSend: sent.add),
      ),
    );
    await tester.pumpAndSettle();
    return sent;
  }

  testWidgets('shows the tone, the language and the neutral Arabic message', (
    tester,
  ) async {
    await pumpReminder(tester);

    expect(find.text('رسالة تذكير'), findsOneWidget);
    expect(find.text('نبرة الرسالة'), findsOneWidget);
    expect(find.text('لطيف'), findsOneWidget);
    expect(find.text('عادي'), findsOneWidget);
    expect(find.text('حازم'), findsOneWidget);
    expect(find.text('لغة الرسالة'), findsOneWidget);
    expect(find.text('عربي'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('معاينة الرسالة'), findsOneWidget);
    expect(find.textContaining('تذكير إن فاتورة'), findsOneWidget);
    expect(find.textContaining('بيتضاف تلقائي'), findsOneWidget);
    expect(find.text('فتح واتساب بالرسالة'), findsOneWidget);
  });

  testWidgets('the firm tone rewrites the message', (tester) async {
    await pumpReminder(tester);
    final neutral = tester.widget<Text>(find.textContaining('تذكير إن فاتورة'));

    await tester.tap(find.text('حازم'));
    await tester.pumpAndSettle();

    expect(find.textContaining('محتاج أعرف موقف الدفع'), findsOneWidget);
    expect(find.text(neutral.data!), findsNothing);
  });

  testWidgets('switching the message language writes it in English', (
    tester,
  ) async {
    await pumpReminder(tester);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.textContaining('a reminder that'), findsOneWidget);
    expect(find.textContaining('EGP 6,000'), findsOneWidget);
    expect(find.textContaining('تذكير إن فاتورة'), findsNothing);
  });

  testWidgets('an English app starts with an English message', (tester) async {
    await pumpReminder(tester, locale: const Locale('en'));

    expect(find.text('Payment reminder'), findsOneWidget);
    expect(find.text('Tone'), findsOneWidget);
    expect(find.textContaining('a reminder that'), findsOneWidget);
    expect(find.text('Open in WhatsApp'), findsOneWidget);
  });

  testWidgets('sending hands over the message on screen', (tester) async {
    final sent = await pumpReminder(tester);

    await tester.tap(find.text('لطيف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فتح واتساب بالرسالة'));
    await tester.pumpAndSettle();

    expect(sent, hasLength(1));
    expect(sent.single, contains('تذكير ودّي'));
  });

  testWidgets('tapping the bubble opens the message for editing', (
    tester,
  ) async {
    await pumpReminder(tester);
    expect(find.text('اضغط على الرسالة لو عايز تعدلها'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.textContaining('تذكير إن فاتورة'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('بتعدل الرسالة'), findsOneWidget);
    expect(find.text('تم'), findsOneWidget);
  });

  testWidgets('an edited message is what gets sent', (tester) async {
    final sent = await pumpReminder(tester);

    await tester.tap(find.textContaining('تذكير إن فاتورة'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'أهلًا أحمد، فاتورتك لسه مستنية.',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();

    expect(find.text('الرسالة معدّلة'), findsOneWidget);
    expect(find.text('رجّع الأصلي'), findsOneWidget);
    expect(find.text('أهلًا أحمد، فاتورتك لسه مستنية.'), findsOneWidget);

    await tester.tap(find.text('فتح واتساب بالرسالة'));
    await tester.pumpAndSettle();
    expect(sent.single, 'أهلًا أحمد، فاتورتك لسه مستنية.');
  });

  testWidgets('restore brings the written message back', (tester) async {
    await pumpReminder(tester);
    final written = tester
        .widget<Text>(find.textContaining('تذكير إن فاتورة'))
        .data!;

    await tester.tap(find.textContaining('تذكير إن فاتورة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'نص تاني');
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رجّع الأصلي'));
    await tester.pumpAndSettle();

    expect(find.text(written), findsOneWidget);
    expect(find.text('اضغط على الرسالة لو عايز تعدلها'), findsOneWidget);
  });

  testWidgets('another tone writes the message again after an edit', (
    tester,
  ) async {
    await pumpReminder(tester);

    await tester.tap(find.textContaining('تذكير إن فاتورة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'نص تاني');
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('حازم'));
    await tester.pumpAndSettle();

    expect(find.text('نص تاني'), findsNothing);
    expect(find.textContaining('محتاج أعرف موقف الدفع'), findsOneWidget);
    expect(find.text('اضغط على الرسالة لو عايز تعدلها'), findsOneWidget);
  });

  testWidgets('an emptied message cannot be sent', (tester) async {
    await pumpReminder(tester);

    await tester.tap(find.textContaining('تذكير إن فاتورة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
