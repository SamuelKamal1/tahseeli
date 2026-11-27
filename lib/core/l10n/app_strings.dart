import 'package:flutter/widgets.dart';

/// Arabic and English strings. Add every user-facing text here, never inline.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('ar'), Locale('en')];

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  bool get isArabic => locale.languageCode == 'ar';

  String _t(String key) => _values[locale.languageCode]![key]!;

  String get newInvoice => _t('newInvoice');
  String get client => _t('client');
  String get clientHint => _t('clientHint');
  String get clientRequired => _t('clientRequired');
  String get amount => _t('amount');
  String get amountHint => _t('amountHint');
  String get amountRequired => _t('amountRequired');
  String get currencyEgp => _t('currencyEgp');
  String get currencyUsd => _t('currencyUsd');
  String get description => _t('description');
  String get descriptionHint => _t('descriptionHint');
  String get dueDate => _t('dueDate');
  String get autoReminder => _t('autoReminder');
  String get autoReminderHint => _t('autoReminderHint');
  String get saveInvoice => _t('saveInvoice');
  String get back => _t('back');
  String get chooseClient => _t('chooseClient');
  String get addNewClient => _t('addNewClient');
  String get invoiceSavedPreview => _t('invoiceSavedPreview');

  static const _values = <String, Map<String, String>>{
    'ar': {
      'newInvoice': 'فاتورة جديدة',
      'client': 'العميل',
      'clientHint': 'اختار عميل أو ضيف جديد...',
      'clientRequired': 'اختار العميل',
      'amount': 'المبلغ',
      'amountHint': '0.00',
      'amountRequired': 'المبلغ مطلوب',
      'currencyEgp': 'ج.م',
      'currencyUsd': r'$',
      'description': 'الوصف',
      'descriptionHint': 'مثلاً: تصميم هوية بصرية',
      'dueDate': 'تاريخ الاستحقاق',
      'autoReminder': 'تذكير تلقائي',
      'autoReminderHint': 'إشعار قبل الاستحقاق بيوم وبعد التأخير',
      'saveInvoice': 'حفظ الفاتورة',
      'back': 'رجوع',
      'chooseClient': 'اختار العميل',
      'addNewClient': 'إضافة عميل جديد',
      'invoiceSavedPreview': 'معاينة فقط: الحفظ هيشتغل في مرحلة الـ Logic',
    },
    'en': {
      'newInvoice': 'New invoice',
      'client': 'Client',
      'clientHint': 'Pick a client or add new...',
      'clientRequired': 'Pick a client',
      'amount': 'Amount',
      'amountHint': '0.00',
      'amountRequired': 'Amount is required',
      'currencyEgp': 'EGP',
      'currencyUsd': 'USD',
      'description': 'Description',
      'descriptionHint': 'e.g. Brand identity',
      'dueDate': 'Due date',
      'autoReminder': 'Auto reminder',
      'autoReminderHint': 'Notifies 1 day before due and after overdue',
      'saveInvoice': 'Save invoice',
      'back': 'Back',
      'chooseClient': 'Choose client',
      'addNewClient': 'Add new client',
      'invoiceSavedPreview': 'Preview only: saving comes in the logic phase',
    },
  };
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppStrings.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}
