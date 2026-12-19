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

  String get invoice => _t('invoice');
  String remainingOf(String total) => _fill('remainingOf', {'total': total});
  String paidWithPercent(String amount, String percent) =>
      _fill('paidWithPercent', {'amount': amount, 'percent': percent});
  String get paidInFull => _t('paidInFull');
  String get noPaymentsYet => _t('noPaymentsYet');
  String get payment => _t('payment');

  String get clientAdded => _t('clientAdded');
  String get add => _t('add');
  String get cancel => _t('cancel');

  String get appName => _t('appName');
  String get homeTab => _t('homeTab');
  String get clientsTab => _t('clientsTab');
  String get contractsTab => _t('contractsTab');
  String get newContract => _t('newContract');
  String get contractTermsSubtitle => _t('contractTermsSubtitle');
  String get contractTitle => _t('contractTitle');
  String get contractTitleHint => _t('contractTitleHint');
  String get contractCustomTerm => _t('contractCustomTerm');
  String get saveContract => _t('saveContract');
  String get makeInvoiceFromContract => _t('makeInvoiceFromContract');
  String get makeInvoiceTitle => _t('makeInvoiceTitle');
  String get makeInvoiceConfirm => _t('makeInvoiceConfirm');
  String get contractInvoiceCreated => _t('contractInvoiceCreated');
  String get contractInvoiceFailed => _t('contractInvoiceFailed');
  String get linkContract => _t('linkContract');
  String get noContractLinked => _t('noContractLinked');
  String get linkContractTitle => _t('linkContractTitle');
  String get linkContractHint => _t('linkContractHint');
  String get contractLinked => _t('contractLinked');
  String get contractLinkFailed => _t('contractLinkFailed');

  /// "فاتورة #12" / "Invoice #12".
  /// "فاتورة #12" / "Invoice #12", used when an invoice has no description.
  String invoiceNumber(int id) => _fill('invoiceNumber', {'id': '$id'});

  String contractInvoice(int id, String title) =>
      _fill('contractInvoice', {'id': '$id', 'title': title});
  String get contractSaved => _t('contractSaved');
  String get saveContractFailed => _t('saveContractFailed');
  String get contractDraft => _t('contractDraft');
  String get contractSent => _t('contractSent');
  String get contractSigned => _t('contractSigned');
  String get noContractsYet => _t('noContractsYet');
  String get noContractsYetHint => _t('noContractsYetHint');

  /// "3 عقود" / "3 contracts".
  String contractCount(int count) => _countPhrase(
    count,
    none: 'contractCountNone',
    one: 'contractCountOne',
    two: 'contractCountTwo',
    few: 'contractCountFew',
    many: 'contractCountMany',
  );

  /// "3 شروط مختارة" / "3 terms picked".
  String contractTermsCount(int count) {
    if (count == 0) return _t('contractTermsNone');
    if (count == 1) return _t('contractTermsOne');
    return _fill('contractTermsMany', {'count': '$count'});
  }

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

  String get sendReminder => _t('sendReminder');
  String get reminderTitle => _t('reminderTitle');
  String get reminderTone => _t('reminderTone');
  String get toneGentle => _t('toneGentle');
  String get toneNeutral => _t('toneNeutral');
  String get toneFirm => _t('toneFirm');
  String get reminderLanguage => _t('reminderLanguage');
  String get languageArabic => _t('languageArabic');
  String get languageEnglish => _t('languageEnglish');
  String get reminderPreview => _t('reminderPreview');
  String get reminderAutoFill => _t('reminderAutoFill');
  String get reminderOpenWhatsApp => _t('reminderOpenWhatsApp');
  String get reminderCopied => _t('reminderCopied');
  String get reminderEditHint => _t('reminderEditHint');
  String get reminderEditing => _t('reminderEditing');
  String get reminderEdited => _t('reminderEdited');
  String get reminderRestore => _t('reminderRestore');
  String get reminderDone => _t('reminderDone');
  String get reminderOpenFailed => _t('reminderOpenFailed');
  String get deleteInvoice => _t('deleteInvoice');
  String get deleteInvoiceTitle => _t('deleteInvoiceTitle');
  String get deleteConfirm => _t('deleteConfirm');
  String get deleteRefusedTitle => _t('deleteRefusedTitle');
  String get deleteRefusedBody => _t('deleteRefusedBody');
  String get deleteRefusedShort => _t('deleteRefusedShort');
  String get invoiceDeleted => _t('invoiceDeleted');
  String get deleteFailed => _t('deleteFailed');
  String get gotIt => _t('gotIt');

  /// "هتتمسح فاتورة #1042 لشركة مدار نهائيًا." / "This deletes invoice #1042
  /// for شركة مدار for good."
  String deleteInvoiceBody(String invoice, String client) =>
      _fill('deleteInvoiceBody', {'invoice': invoice, 'client': client});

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

  String get searchClientsHint => _t('searchClientsHint');
  String get noClientsYet => _t('noClientsYet');
  String get noClientsYetHint => _t('noClientsYetHint');
  String get noClientsFound => _t('noClientsFound');
  String get addClient => _t('addClient');

  /// "8 عملاء" / "8 clients".
  String clientCount(int count) => _countPhrase(
    count,
    none: 'clientCountNone',
    one: 'clientCountOne',
    two: 'clientCountTwo',
    few: 'clientCountFew',
    many: 'clientCountMany',
  );

  /// "8 عملاء · إجمالي مستحق 20,500 ج.م" / "8 clients · EGP 20,500 outstanding".
  String clientsSummary(int count, String total) =>
      _fill('clientsSummary', {'clients': clientCount(count), 'total': total});

  /// "3 فواتير مفتوحة · متأخر" / "3 open invoices · overdue".
  String openInvoices(int count, {required bool overdue}) {
    final invoices = _countPhrase(
      count,
      none: 'openInvoicesNone',
      one: 'openInvoicesOne',
      two: 'openInvoicesTwo',
      few: 'openInvoicesFew',
      many: 'openInvoicesMany',
    );
    return overdue
        ? _fill('openInvoicesOverdue', {'invoices': invoices})
        : invoices;
  }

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
      'clientAdded': 'تم إضافة العميل',
      'add': 'إضافة',
      'cancel': 'إلغاء',
      'appName': 'تحصيلي',
      'homeTab': 'الرئيسية',
      'clientsTab': 'العملاء',
      'contractsTab': 'العقود',
      'newContract': 'عقد جديد',
      'contractTermsSubtitle': 'اختار الشروط اللي تناسب الشغلانة',
      'contractTitle': 'اسم العقد',
      'contractTitleHint': 'مثلاً: تصميم هوية بصرية',
      'contractCustomTerm': 'شرط خاص بيك (عربي + إنجليزي)',
      'saveContract': 'حفظ العقد',
      'makeInvoiceFromContract': 'اعمل فاتورة',
      'makeInvoiceTitle': 'فاتورة من العقد',
      'makeInvoiceConfirm': 'اعمل الفاتورة',
      'invoiceNumber': 'فاتورة #{id}',
      'contractInvoice': 'فاتورة #{id}',
      'contractInvoiceCreated': 'تم إنشاء الفاتورة من العقد',
      'contractInvoiceFailed': 'معرفناش نعمل الفاتورة، جرب تاني',
      'linkContract': 'اربط بعقد',
      'noContractLinked': 'مفيش عقد مرتبط',
      'linkContractTitle': 'اربط الفاتورة بعقد',
      'linkContractHint': 'عقود نفس العميل اللي لسه من غير فاتورة',
      'contractLinked': 'تم ربط الفاتورة بالعقد',
      'contractLinkFailed': 'معرفناش نربط العقد، جرب تاني',
      'contractSaved': 'تم حفظ العقد',
      'saveContractFailed': 'معرفناش نحفظ العقد، جرب تاني',
      'contractDraft': 'مسودة',
      'contractSent': 'متبعت للعميل',
      'contractSigned': 'موقّع',
      'noContractsYet': 'مفيش عقود لسه',
      'noContractsYetHint': 'ابدأ عقد جديد، اختار شروطه، وابعته للعميل يوقّعه',
      'contractCountNone': 'مفيش عقود',
      'contractCountOne': 'عقد واحد',
      'contractCountTwo': 'عقدين',
      'contractCountFew': '{count} عقود',
      'contractCountMany': '{count} عقد',
      'contractTermsNone': 'مفيش شروط مختارة',
      'contractTermsOne': 'شرط واحد مختار',
      'contractTermsMany': '{count} شروط مختارة',
      'userFirstName': 'سامويل',
      'recordPayment': 'تسجيل دفعة',
      'invoice': 'فاتورة',
      'remainingOf': 'المتبقي من أصل {total}',
      'paidWithPercent': 'اتدفع {amount} ({percent})',
      'paidInFull': 'مدفوعة بالكامل',
      'noPaymentsYet': 'لسه مفيش دفعات',
      'payment': 'دفعة',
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
      'clientsSummary': '{clients} · إجمالي مستحق {total}',
      'clientCountNone': 'مفيش عملاء',
      'clientCountOne': 'عميل واحد',
      'clientCountTwo': 'عميلين',
      'clientCountFew': '{count} عملاء',
      'clientCountMany': '{count} عميل',
      'searchClientsHint': 'دوّر على عميل…',
      'openInvoicesNone': 'مفيش فواتير مفتوحة',
      'openInvoicesOne': 'فاتورة مفتوحة',
      'openInvoicesTwo': 'فاتورتين مفتوحتين',
      'openInvoicesFew': '{count} فواتير مفتوحة',
      'openInvoicesMany': '{count} فاتورة مفتوحة',
      'openInvoicesOverdue': '{invoices} · متأخر',
      'noClientsYet': 'لسه مفيش عملاء',
      'noClientsYetHint': 'ابدأ بإضافة أول عميل من الزرار فوق',
      'noClientsFound': 'مفيش عميل بالاسم ده',
      'addClient': 'إضافة عميل',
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
      'sendReminder': 'إرسال تذكير',
      'reminderTitle': 'رسالة تذكير',
      'reminderTone': 'نبرة الرسالة',
      'toneGentle': 'لطيف',
      'toneNeutral': 'عادي',
      'toneFirm': 'حازم',
      'reminderLanguage': 'لغة الرسالة',
      'languageArabic': 'عربي',
      'languageEnglish': 'English',
      'reminderPreview': 'معاينة الرسالة',
      'reminderAutoFill':
          'بيتضاف تلقائي: اسم العميل، الوصف، المبلغ، وتاريخ الاستحقاق',
      'reminderOpenWhatsApp': 'فتح واتساب بالرسالة',
      'reminderCopied': 'الرسالة اتنسخت، الصقها في واتساب',
      'reminderEditHint': 'اضغط على الرسالة لو عايز تعدلها',
      'reminderEditing': 'بتعدل الرسالة',
      'reminderEdited': 'الرسالة معدّلة',
      'reminderRestore': 'رجّع الأصلي',
      'reminderDone': 'تم',
      'reminderOpenFailed': 'معرفناش نفتح واتساب، ولكن تم نسخ الرسالة',
      'deleteInvoice': 'حذف الفاتورة',
      'deleteInvoiceTitle': 'حذف الفاتورة؟',
      'deleteInvoiceBody':
          'هتتمسح {invoice} لـ{client} نهائيًا. مفيش دفعات مسجلة عليها.',
      'deleteConfirm': 'احذف',
      'deleteRefusedTitle': 'مش هينفع تتحذف',
      'deleteRefusedBody': 'الفاتورة عليها دفعات مسجلة، والدفعات دي سجل للفلوس اللي اتدخلت. لو فيها غلط، عدّلها بدل ما تمسحها.',
      'deleteRefusedShort': 'الفاتورة عليها دفعات مسجلة، فمش هتتحذف',
      'invoiceDeleted': 'تم حذف الفاتورة',
      'deleteFailed': 'معرفناش نحذف الفاتورة، جرب تاني',
      'gotIt': 'تمام',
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
      'clientAdded': 'Client added',
      'add': 'Add',
      'cancel': 'Cancel',
      'appName': 'Tahseeli',
      'homeTab': 'Home',
      'clientsTab': 'Clients',
      'contractsTab': 'Contracts',
      'newContract': 'New contract',
      'contractTermsSubtitle': 'Pick the terms that fit the job',
      'contractTitle': 'Contract title',
      'contractTitleHint': 'e.g. Brand identity design',
      'contractCustomTerm': 'Your own term (Arabic + English)',
      'saveContract': 'Save contract',
      'makeInvoiceFromContract': 'Make invoice',
      'makeInvoiceTitle': 'Invoice from the contract',
      'makeInvoiceConfirm': 'Make the invoice',
      'invoiceNumber': 'Invoice #{id}',
      'contractInvoice': 'Invoice #{id}',
      'contractInvoiceCreated': 'Invoice created from the contract',
      'contractInvoiceFailed': 'Could not create the invoice. Try again',
      'linkContract': 'Link a contract',
      'noContractLinked': 'No contract linked',
      'linkContractTitle': 'Link this invoice to a contract',
      'linkContractHint':
          'The same client’s contracts that have no invoice yet',
      'contractLinked': 'Invoice linked to the contract',
      'contractLinkFailed': 'Could not link the contract. Try again',
      'contractSaved': 'Contract saved',
      'saveContractFailed': 'Could not save the contract. Try again',
      'contractDraft': 'Draft',
      'contractSent': 'Sent to client',
      'contractSigned': 'Signed',
      'noContractsYet': 'No contracts yet',
      'noContractsYetHint': 'Start a new contract, pick its terms, and send it to the client to sign',
      'contractCountNone': 'No contracts',
      'contractCountOne': '1 contract',
      'contractCountTwo': '2 contracts',
      'contractCountFew': '{count} contracts',
      'contractCountMany': '{count} contracts',
      'contractTermsNone': 'No terms picked',
      'contractTermsOne': '1 term picked',
      'contractTermsMany': '{count} terms picked',
      'userFirstName': 'Samuel',
      'recordPayment': 'Record payment',
      'invoice': 'Invoice',
      'remainingOf': 'Remaining of {total}',
      'paidWithPercent': '{amount} paid ({percent})',
      'paidInFull': 'Paid in full',
      'noPaymentsYet': 'No payments yet',
      'payment': 'Payment',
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

      'clientsSummary': '{clients} · {total} outstanding',
      'clientCountNone': 'No clients',
      'clientCountOne': '1 client',
      'clientCountTwo': '2 clients',
      'clientCountFew': '{count} clients',
      'clientCountMany': '{count} clients',
      'searchClientsHint': 'Search clients…',
      'openInvoicesNone': 'No open invoices',
      'openInvoicesOne': '1 open invoice',
      'openInvoicesTwo': '2 open invoices',
      'openInvoicesFew': '{count} open invoices',
      'openInvoicesMany': '{count} open invoices',
      'openInvoicesOverdue': '{invoices} · overdue',
      'noClientsYet': 'No clients yet',
      'noClientsYetHint': 'Add your first client with the button above',
      'noClientsFound': 'No client with that name',
      'addClient': 'Add client',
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
      'sendReminder': 'Send reminder',
      'reminderTitle': 'Payment reminder',
      'reminderTone': 'Tone',
      'toneGentle': 'Gentle',
      'toneNeutral': 'Neutral',
      'toneFirm': 'Firm',
      'reminderLanguage': 'Message language',
      'languageArabic': 'العربية',
      'languageEnglish': 'English',
      'reminderPreview': 'Preview',
      'reminderAutoFill':
          'Auto-filled: client name, description, amount, and due date',
      'reminderOpenWhatsApp': 'Open in WhatsApp',
      'reminderCopied': 'Message copied, paste it in WhatsApp',
      'reminderEditHint': 'Tap the message to edit it',
      'reminderEditing': 'Editing the message',
      'reminderEdited': 'Message edited',
      'reminderRestore': 'Restore original',
      'reminderDone': 'Done',
      'reminderOpenFailed':
          'Could not open WhatsApp, but the message was copied',
      'deleteInvoice': 'Delete invoice',
      'deleteInvoiceTitle': 'Delete this invoice?',
      'deleteInvoiceBody': 'This deletes {invoice} for {client} for good. No payments are recorded on it.',
      'deleteConfirm': 'Delete',
      'deleteRefusedTitle': 'This invoice cannot be deleted',
      'deleteRefusedBody': 'Payments are recorded on this invoice, and those payments are the record of money that came in. If something is wrong, edit it instead of deleting it.',
      'deleteRefusedShort':
          'Payments are recorded on this invoice, so it cannot be deleted',
      'invoiceDeleted': 'Invoice deleted',
      'deleteFailed': 'Could not delete the invoice. Try again',
      'gotIt': 'Got it',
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
