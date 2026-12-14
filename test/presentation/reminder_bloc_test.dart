import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tahseeli/core/money/currency.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_draft.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_language.dart';
import 'package:tahseeli/features/reminder/domain/entities/reminder_tone.dart';
import 'package:tahseeli/features/reminder/presentation/bloc/reminder_bloc.dart';
import 'package:tahseeli/features/reminder/presentation/bloc/reminder_event.dart';
import 'package:tahseeli/features/reminder/presentation/bloc/reminder_feedback.dart';

import '../support/fake_reminder_launcher.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final draft = ReminderDraft(
    clientName: 'أحمد سامي',
    description: 'تصميم الهوية البصرية',
    amountMinor: 600000,
    currency: Currency.egp,
    dueDate: DateTime(2026, 11, 30),
  );

  late FakeReminderLauncher launcher;
  late ReminderBloc bloc;

  setUp(() {
    launcher = FakeReminderLauncher();
    bloc = ReminderBloc(
      draft: draft,
      whatsapp: '+201012345678',
      launcher: launcher,
      language: ReminderLanguage.arabic,
    );
  });

  tearDown(() => bloc.close());

  test('starts with the neutral message in the app language', () {
    expect(bloc.state.tone, ReminderTone.neutral);
    expect(bloc.state.language, ReminderLanguage.arabic);
    expect(bloc.state.message, contains('تذكير إن فاتورة'));
    expect(bloc.state.isEdited, isFalse);
    expect(bloc.state.canSend, isTrue);
  });

  test('a new tone writes the message again and clears the edit', () async {
    bloc.add(const ReminderMessageChanged('نص من عندي'));
    await pumpEventQueue();
    expect(bloc.state.isEdited, isTrue);

    bloc.add(const ReminderToneChanged(ReminderTone.firm));
    await pumpEventQueue();

    expect(bloc.state.message, contains('محتاج أعرف موقف الدفع'));
    expect(bloc.state.isEdited, isFalse);
  });

  test('a new language writes the message again', () async {
    bloc.add(const ReminderLanguageChanged(ReminderLanguage.english));
    await pumpEventQueue();

    expect(bloc.state.message, startsWith('Hi أحمد سامي,'));
    expect(bloc.state.language, ReminderLanguage.english);
  });

  test('typing marks the message as edited and restore clears it', () async {
    bloc.add(const ReminderMessageChanged('رسالة من عندي'));
    await pumpEventQueue();
    expect(bloc.state.isEdited, isTrue);
    expect(bloc.state.message, 'رسالة من عندي');

    bloc.add(const ReminderRestoreRequested());
    await pumpEventQueue();

    expect(bloc.state.isEdited, isFalse);
    expect(bloc.state.message, contains('تذكير إن فاتورة'));
  });

  test('sending hands the number and the message to WhatsApp', () async {
    bloc.add(const ReminderMessageChanged('رسالة معدّلة'));
    await pumpEventQueue();
    bloc.add(const ReminderSendRequested());
    await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == ReminderFeedbackKind.opened,
    );

    expect(launcher.opened.single.whatsapp, '+201012345678');
    expect(launcher.opened.single.message, 'رسالة معدّلة');
    expect(bloc.state.isSending, isFalse);
  });

  test('a launch that fails reports it instead of staying silent', () async {
    launcher.result = false;

    bloc.add(const ReminderSendRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == ReminderFeedbackKind.openFailed,
    );

    expect(state.feedback?.kind, ReminderFeedbackKind.openFailed);
  });

  test('a launch that throws is reported the same way', () async {
    launcher.throws = true;

    bloc.add(const ReminderSendRequested());
    final state = await bloc.stream.firstWhere(
      (state) => state.feedback?.kind == ReminderFeedbackKind.openFailed,
    );

    expect(state.feedback?.kind, ReminderFeedbackKind.openFailed);
  });

  test('an empty message is never sent', () async {
    bloc.add(const ReminderMessageChanged('   '));
    await pumpEventQueue();

    expect(bloc.state.canSend, isFalse);
    bloc.add(const ReminderSendRequested());
    await pumpEventQueue();

    expect(launcher.opened, isEmpty);
  });
}
