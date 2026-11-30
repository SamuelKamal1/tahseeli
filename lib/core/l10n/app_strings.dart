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
  String get editInvoice => _t('editInvoice');
  String get amountInvalid => _t('amountInvalid');
  String get invoiceSaved => _t('invoiceSaved');
  String get saveFailed => _t('saveFailed');
  String get loadFailed => _t('loadFailed');
  String get retry => _t('retry');
  String get newClient => _t('newClient');
  String get clientName => _t('clientName');
  String get clientNameRequired => _t('clientNameRequired');
  String get whatsappOptional => _t('whatsappOptional');
  String get whatsappInvalid => _t('whatsappInvalid');
  String get addClientFailed => _t('addClientFailed');
  String get add => _t('add');
  String get cancel => _t('cancel');

  String get appName => _t('appName');
  String get homeTab => _t('homeTab');
  String get clientsTab => _t('clientsTab');
  String get contractsTab => _t('contractsTab');
  String get dueSoon => _t('dueSoon');
  String get overdue => _t('overdue');
  String get collectedThisMonth => _t('collectedThisMonth');
  String get usdCardTitle => _t('usdCardTitle');
  String get filterAll => _t('filterAll');
  String get filterDueSoon => _t('filterDueSoon');
  String get filterOverdue => _t('filterOverdue');
  String get filterPaid => _t('filterPaid');
  String get sortTitle => _t('sortTitle');
  String get sortByUrgency => _t('sortByUrgency');
  String get sortByAmount => _t('sortByAmount');
  String get sortByClientName => _t('sortByClientName');
  String get emptyInvoices => _t('emptyInvoices');
  String get comingSoon => _t('comingSoon');
  String get clientsComingSoon => _t('clientsComingSoon');
  String get contractsComingSoon => _t('contractsComingSoon');
  String get userFirstName => _t('userFirstName');

  String get recordPayment => _t('recordPayment');
  String get paymentAmount => _t('paymentAmount');
  String get paymentDate => _t('paymentDate');
  String get paymentToday => _t('paymentToday');
  String get confirmPayment => _t('confirmPayment');
  String get undo => _t('undo');
  String get paymentTooLarge => _t('paymentTooLarge');
  String get usdRateTitle => _t('usdRateTitle');
  String get usdRateHint => _t('usdRateHint');
  String get usdRateField => _t('usdRateField');
  String get usdRateInvalid => _t('usdRateInvalid');
  String get save => _t('save');
  String get removeRate => _t('removeRate');
  String get usdRateButton => _t('usdRateButton');
  String get paymentFailed => _t('paymentFailed');
  String get rateSaved => _t('rateSaved');
  String get rateRemoved => _t('rateRemoved');
  String get rateFailed => _t('rateFailed');

  /// "أهلاً سامويل، عندك 3 فواتير محتاجة متابعة" / "Hi Samuel, 3 invoices need your attention".
  String homeGreeting(int attentionCount) => _fill('homeGreeting', {
    'name': userFirstName,
    'attention': _countPhrase(
      attentionCount,
      none: 'attentionNone',
      one: 'attentionOne',
      two: 'attentionTwo',
      few: 'attentionFew',
      many: 'attentionMany',
    ),
  });

  /// "فاتورتين" / "2 invoices".
  String invoiceCount(int count) => _countPhrase(
    count,
    none: 'invoiceCountNone',
    one: 'invoiceCountOne',
    two: 'invoiceCountTwo',
    few: 'invoiceCountFew',
    many: 'invoiceCountMany',
  );

  String dueOn(String date) => _fill('dueOn', {'date': date});

  /// "متبقي 12,000 ج.م" / "EGP 12,000 remaining".
  String paymentRemaining(String amount) =>
      _fill('paymentRemaining', {'amount': amount});

  /// "من 12,000 ج.م" / "of EGP 12,000".
  String paidOf(String amount) => _fill('paidOf', {'amount': amount});

  /// "تم تسجيل دفعة 12,000 ج.م" / "Payment of EGP 12,000 recorded".
  String paymentRecorded(String amount) =>
      _fill('paymentRecorded', {'amount': amount});

  String paidOn(String date) => _fill('paidOn', {'date': date});

  /// "متأخر 12 يوم" / "12 days overdue".
  String overdueForDays(int days) => _countPhrase(
    days,
    none: 'overdueNone',
    one: 'overdueOne',
    two: 'overdueTwo',
    few: 'overdueFew',
    many: 'overdueMany',
  );

  /// "+18% عن الشهر اللي فات" / "+18% vs last month".
  String changeVsLastMonth(int percent) => _fill('changeVsLastMonth', {
    'change': '${percent >= 0 ? '+' : ''}$percent%',
  });

  String _fill(String key, Map<String, String> values) {
    var text = _t(key);
    for (final entry in values.entries) {
      text = text.replaceAll('{${entry.key}}', entry.value);
    }
    return text;
  }

  /// Arabic has five count forms; English reuses the same keys with one
  /// singular and one plural template.
  String _countPhrase(
    int count, {
    required String none,
    required String one,
    required String two,
    required String few,
    required String many,
  }) {
    final String key;
    if (count == 0) {
      key = none;
    } else if (count == 1) {
      key = one;
    } else if (count == 2) {
      key = two;
    } else {
      final remainder = count % 100;
      key = remainder >= 3 && remainder <= 10 ? few : many;
    }
    return _fill(key, {'count': '$count'});
  }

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
      'editInvoice': 'تعديل الفاتورة',
      'amountInvalid': 'المبلغ غير صحيح',
      'invoiceSaved': 'تم حفظ الفاتورة',
      'saveFailed': 'معرفناش نحفظ الفاتورة، جرب تاني',
      'loadFailed': 'معرفناش نفتح البيانات',
      'retry': 'حاول تاني',
      'newClient': 'عميل جديد',
      'clientName': 'اسم العميل',
      'clientNameRequired': 'اكتب اسم العميل',
      'whatsappOptional': 'رقم واتساب (اختياري)',
      'whatsappInvalid': 'الرقم غير صحيح',
      'addClientFailed': 'معرفناش نضيف العميل، جرب تاني',
      'add': 'إضافة',
      'cancel': 'إلغاء',
      'appName': 'تحصيلي',
      'homeTab': 'الرئيسية',
      'clientsTab': 'العملاء',
      'contractsTab': 'العقود',
      'userFirstName': 'سامويل',
      'recordPayment': 'تسجيل دفعة',
      'paymentAmount': 'المبلغ المدفوع',
      'paymentRemaining': 'متبقي {amount}',
      'paymentDate': 'التاريخ',
      'paymentToday': 'اليوم',
      'confirmPayment': 'تأكيد الدفع',
      'undo': 'تراجع',
      'paymentTooLarge': 'المبلغ أكبر من الباقي',
      'paidOf': 'من {amount}',
      'paymentRecorded': 'تم تسجيل دفعة {amount}',
      'usdRateTitle': 'سعر الدولار',
      'usdRateHint':
          'اكتب سعر الدولار بالجنيه، والتقريب هيظهر في كارت الدولار.',
      'usdRateField': '1 دولار = ؟ جنيه',
      'usdRateInvalid': 'اكتب سعر صحيح',
      'save': 'حفظ',
      'removeRate': 'مسح السعر',
      'usdRateButton': 'سعر الدولار',
      'paymentFailed': 'معرفناش نسجل الدفعة، جرب تاني',
      'rateSaved': 'تم حفظ سعر الدولار',
      'rateRemoved': 'تم مسح سعر الدولار',
      'rateFailed': 'معرفناش نحفظ السعر، جرب تاني',
      'homeGreeting': 'أهلاً {name}، {attention}',
      'attentionNone': 'مفيش فواتير محتاجة متابعة',
      'attentionOne': 'عندك فاتورة واحدة محتاجة متابعة',
      'attentionTwo': 'عندك فاتورتين محتاجين متابعة',
      'attentionFew': 'عندك {count} فواتير محتاجة متابعة',
      'attentionMany': 'عندك {count} فاتورة محتاجة متابعة',
      'invoiceCountNone': 'مفيش فواتير',
      'invoiceCountOne': 'فاتورة واحدة',
      'invoiceCountTwo': 'فاتورتين',
      'invoiceCountFew': '{count} فواتير',
      'invoiceCountMany': '{count} فاتورة',
      'dueSoon': 'مستحقات قريبة',
      'overdue': 'متأخر',
      'collectedThisMonth': 'اتحصّل الشهر ده',
      'usdCardTitle': 'بالدولار',
      'changeVsLastMonth': '{change} عن الشهر اللي فات',
      'filterAll': 'الكل',
      'filterDueSoon': 'قرب',
      'filterOverdue': 'متأخر',
      'filterPaid': 'مدفوع',
      'dueOn': 'يستحق {date}',
      'paidOn': 'دُفع {date}',
      'overdueNone': 'متأخر',
      'overdueOne': 'متأخر يوم',
      'overdueTwo': 'متأخر يومين',
      'overdueFew': 'متأخر {count} أيام',
      'overdueMany': 'متأخر {count} يوم',
      'sortTitle': 'ترتيب الفواتير',
      'sortByUrgency': 'الأهم الأول',
      'sortByAmount': 'الأكبر مبلغ',
      'sortByClientName': 'اسم العميل',
      'emptyInvoices': 'مفيش فواتير في الفلتر ده',
      'comingSoon': 'قريباً',
      'clientsComingSoon': 'شاشة العملاء لسه بتتبني',
      'contractsComingSoon': 'شاشة العقود لسه بتتبني',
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
      'editInvoice': 'Edit invoice',
      'amountInvalid': 'Enter a valid amount',
      'invoiceSaved': 'Invoice saved',
      'saveFailed': 'Could not save the invoice. Try again',
      'loadFailed': 'Could not load the data',
      'retry': 'Try again',
      'newClient': 'New client',
      'clientName': 'Client name',
      'clientNameRequired': 'Enter the client name',
      'whatsappOptional': 'WhatsApp number (optional)',
      'whatsappInvalid': 'Number is not valid',
      'addClientFailed': 'Could not add the client. Try again',
      'add': 'Add',
      'cancel': 'Cancel',
      'appName': 'Tahseeli',
      'homeTab': 'Home',
      'clientsTab': 'Clients',
      'contractsTab': 'Contracts',
      'userFirstName': 'Samuel',
      'recordPayment': 'Record payment',
      'paymentAmount': 'Amount paid',
      'paymentRemaining': '{amount} remaining',
      'paymentDate': 'Date',
      'paymentToday': 'Today',
      'confirmPayment': 'Confirm payment',
      'undo': 'Undo',
      'paymentTooLarge': 'Amount is more than the remaining',
      'paidOf': 'of {amount}',
      'paymentRecorded': 'Payment of {amount} recorded',
      'usdRateTitle': 'USD rate',
      'usdRateHint': 'Enter the USD rate in EGP and the USD card shows the approximate amount.',
      'usdRateField': '1 USD = ? EGP',
      'usdRateInvalid': 'Enter a valid rate',
      'save': 'Save',
      'removeRate': 'Remove rate',
      'usdRateButton': 'USD rate',
      'paymentFailed': 'Could not record the payment. Try again',
      'rateSaved': 'USD rate saved',
      'rateRemoved': 'USD rate removed',
      'rateFailed': 'Could not save the rate. Try again',
      'homeGreeting': 'Hi {name}, {attention}',
      'attentionNone': 'no invoices need your attention',
      'attentionOne': '1 invoice needs your attention',
      'attentionTwo': '2 invoices need your attention',
      'attentionFew': '{count} invoices need your attention',
      'attentionMany': '{count} invoices need your attention',
      'invoiceCountNone': 'No invoices',
      'invoiceCountOne': '1 invoice',
      'invoiceCountTwo': '2 invoices',
      'invoiceCountFew': '{count} invoices',
      'invoiceCountMany': '{count} invoices',
      'dueSoon': 'Due soon',
      'overdue': 'Overdue',
      'collectedThisMonth': 'Collected this month',
      'usdCardTitle': 'In USD',
      'changeVsLastMonth': '{change} vs last month',
      'filterAll': 'All',
      'filterDueSoon': 'Due soon',
      'filterOverdue': 'Overdue',
      'filterPaid': 'Paid',
      'dueOn': 'due {date}',
      'paidOn': 'paid {date}',
      'overdueNone': 'Overdue',
      'overdueOne': '1 day overdue',
      'overdueTwo': '2 days overdue',
      'overdueFew': '{count} days overdue',
      'overdueMany': '{count} days overdue',
      'sortTitle': 'Sort invoices',
      'sortByUrgency': 'Most urgent first',
      'sortByAmount': 'Largest amount',
      'sortByClientName': 'Client name',
      'emptyInvoices': 'No invoices in this filter',
      'comingSoon': 'Coming soon',
      'clientsComingSoon': 'The clients screen is still being built',
      'contractsComingSoon': 'The contracts screen is still being built',
    },
  };
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => AppStrings.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}
