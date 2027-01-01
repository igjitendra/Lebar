import 'package:lebar_book/core/i18n/app_languages.dart';
import 'package:lebar_book/core/i18n/translations/translations.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';

class AppStrings {
  const AppStrings({required this.lang});

  /// Active language code (see [AppLanguages]).
  final String lang;

  factory AppStrings.fromCode(String code) =>
      AppStrings(lang: AppLanguages.normalize(code));

  static String _currentLang = 'hi';

  /// Strings for the language currently selected in Settings. For helpers
  /// that have no BuildContext (share texts, controllers). Updated by
  /// SettingsController.
  static AppStrings get current => AppStrings(lang: _currentLang);

  static void setCurrentLanguage(String code) {
    _currentLang = AppLanguages.normalize(code);
  }

  /// True only for Hindi. Code that still branches on this shows English for
  /// every other language — prefer [t] for new text.
  bool get hindi => lang == 'hi';

  AppLanguage get language => AppLanguages.byCode(lang);

  /// Returns the text for the active language.
  ///
  /// [hi] and [en] are the Hindi and English texts (already interpolated).
  /// Other languages are looked up in the translation tables by [key]
  /// (defaults to [en]); keys may contain `{0}`, `{1}`… placeholders that are
  /// filled from [args]. Missing translations fall back to English. Any ₹ in
  /// the result is swapped for the active currency symbol.
  String t(String hi, String en, [String? key, List<Object?> args = const []]) {
    final String out;
    if (lang == 'hi') {
      out = hi;
    } else if (lang == 'en') {
      out = en;
    } else {
      final tr = AppTranslations.lookup(lang, key ?? en);
      if (tr == null) {
        out = en;
      } else {
        var filled = tr;
        for (var i = 0; i < args.length; i++) {
          filled = filled.replaceAll('{$i}', '${args[i]}');
        }
        out = filled;
      }
    }
    return AppFormatters.localizeCurrency(out);
  }

  String get appTitle => t('लेबर बुक', 'Lebar Book');

  // Tabs
  String get tabLebarBook => t('लेबर बुक', 'Lebar Book');
  String get tabRoomBook => t('रूम बुक', 'Room Book');
  String get tabTools => t('टूल्स', 'Tools');
  String get tabReports => t('रिपोर्ट', 'Reports');

  // Common
  String get save => t('सेव करें', 'Save');
  String get cancel => t('रद्द करें', 'Cancel');
  String get delete => t('हटाएँ', 'Delete');
  String get edit => t('बदलें', 'Edit');
  String get add => t('जोड़ें', 'Add');
  String get clear => t('साफ़ करें', 'Clear');
  String get close => t('बंद करें', 'Close');
  String get confirm => t('पक्का करें', 'Confirm');
  String get today => t('आज', 'Today');
  String get optional => t('वैकल्पिक', 'Optional');
  String get done => t('हो गया', 'Done');
  String get share => t('शेयर करें', 'Share');
  String get ok => t('ठीक है', 'OK');
  String get next => t('आगे बढ़ें', 'Next');

  // Onboarding (4-Step Flow)
  String get onbKicker =>
      t('आपका डिजिटल हाजिरी रजिस्टर', 'YOUR OFFLINE WORK LEDGER');
  String get welcomeTitle => t('लेबर बुक', 'Lebar Book');
  String get welcomeSubtitle => t('हाजिरी, ओवरटाइम और रूम खर्च का पक्का हिसाब।', 'Attendance, overtime, proofs & room expenses.');
  String get onbFreeTitle =>
      t('100% फ्री, कोई सब्सक्रिप्शन नहीं', '100% Free, No Subscription');
  String get onbFreeBody => t('सभी कोर फीचर्स बिना किसी मासिक चार्ज के', 'Core features unlocked without subscriptions');
  String get onbOfflineTitle =>
      t('100% ऑफ़लाइन और प्राइवेट', '100% Offline & Private');
  String get onbOfflineBody => t('बिना इंटरनेट भी चले, सारा डेटा फोन में', 'Works offline, saved on phone');
  String get onbBackupTitle =>
      t('बैकअप और PDF शेयर', 'Backup & PDF Share');
  String get onbBackupBody => t('ठेकेदार को WhatsApp पर प्रूफ रिपोर्ट भेजें', 'Share timestamped PDFs on WhatsApp');

  String onbStepLabel(int step, int total) =>
      t('स्टेप $step / $total', 'STEP $step OF $total', 'STEP {0} OF {1}', [step, total]);

  String get onbStep1Title => t('हाजिरी, OT और पक्का फोटो प्रूफ', '1-Tap Attendance & Photo Proof');
  String get onbStep1Body => t('1 टैप में हाजिरी लगाएँ — फोटो पर तारीख व समय खुद छपता है।', '1-tap attendance with auto date-time photo proofs.');

  String get onbStep2Title => t('रूम का राशन और किराया, बराबर हिसाब', 'Smart Room Expense Auto-Split');
  String get onbStep2Body => t('राशन-किराया ऑटो बंटे — कौन किसको देगा तुरंत जानें।', 'Split ration & rent fairly, settle in 1 tap.');

  String get onbStep3Title =>
      t('अपनी दिहाड़ी या सैलरी सेट करें', 'Set Your Wage & OT Rate');
  String get onbStep3Body =>
      t('सेटिंग्स से कभी भी बदलें।', 'Update anytime in Settings.');

  String get yourNameLabel =>
      t('आपका नाम (वैकल्पिक)', 'Your Name (Optional)');
  String get yourNameHint => t('जैसे: राहुल कुमार', 'e.g. Rahul Kumar');
  String get salaryModeTitle =>
      t('सैलरी का तरीका चुनें', 'Select Salary Mode');
  String get startApp => t('लेबर बुक शुरू करें', 'Start Lebar Book');
  String get skipForNow => t('अभी छोड़ें', 'Skip');

  String onbLiveExample(String formattedTotal) => t('उदाहरण (26 दिन + 10h OT): $formattedTotal', 'Example (26d + 10h OT): $formattedTotal', 'Example (26d + 10h OT): {0}', [formattedTotal]);

  // Wage & Salary
  String get dailyWageShort => t('दिहाड़ी', 'Daily');
  String get monthlySalaryShort => t('मासिक', 'Monthly');
  String get dailyRateLabel =>
      t('रोज़ की दिहाड़ी (₹)', 'Daily Wage Rate (₹)');
  String get monthlyRateLabel =>
      t('महीने की सैलरी (₹)', 'Monthly Salary (₹)');
  String get otRateLabel =>
      t('ओवरटाइम रेट (₹ / घंटा)', 'OT Rate (₹ / Hour)');
  String get otModeTitle =>
      t('ओवरटाइम (OT) हिसाब का तरीका', 'Overtime (OT) Calculation Mode');
  String get shiftHoursLabel =>
      t('सामान्य ड्यूटी घंटे (Shift)', 'Normal Duty Shift Hours');

  String otModeLabel(OtRateMode mode) => switch (mode) {
    OtRateMode.fixedHourly => t('फिक्स ₹/घंटा', 'Fixed ₹/hr'),
    OtRateMode.single1x => t('1x सामान्य', '1x Single'),
    OtRateMode.oneAndHalf15x => t('1.5x रेट', '1.5x Rate'),
    OtRateMode.double2x => t('2x डबल OT', '2x Double'),
  };

  String get applyRateToMonthTitle => t('इस महीने की पुरानी एंट्रीज़ अपडेट करें', 'Apply new rate to this month\'s entries');
  String applyRateToMonthSub(String monthLabel, int count) => t('$monthLabel की $count दर्ज हाजिरी नए रेट से जुड़ेंगी', 'Recalculate $count saved days in $monthLabel with this rate', 'Recalculate {0} saved days in {1} with this rate', [count, monthLabel]);
  String ratesUpdatedToast(int count) => t('$count दिनों की कमाई नए रेट पर अपडेट हुई', 'Updated rates for $count entries', 'Updated rates for {0} entries', [count]);

  String get monthlyDaysBasis =>
      t('मासिक दिन गणना', 'Monthly Days Basis');
  String get basisCalendar =>
      t('महीने के दिन (28–31)', 'Calendar Days (28–31)');
  String get basis26 => t('26 काम के दिन', '26 Working Days');
  String get basis30 => t('30 दिन फिक्स', '30 Fixed Days');

  String wageBasisLabel(MonthlyBasis basis) => switch (basis) {
    MonthlyBasis.calendarDays => basisCalendar,
    MonthlyBasis.fixed26 => basis26,
    MonthlyBasis.fixed30 => basis30,
  };

  // Lebar Book Tab
  String get netPayable => t('बकाया सैलरी', 'Net Payable');
  String get totalEarned => t('कुल कमाई', 'Gross Earned');
  String get basePayLabel => t('बेस कमाई', 'Base Pay');
  String get otPayLabel => t('ओवरटाइम', 'OT Pay');
  String get daysWorked => t('दिन', 'Days');
  String get overtime => t('ओवरटाइम', 'Overtime');
  String get advance => t('एडवांस', 'Advance');
  String get advanceKharchi =>
      t('खर्ची / एडवांस (₹)', 'Kharchi / Advance (₹)');
  String get present => t('हाजिर (P)', 'Present (P)');
  String get paidHoliday => t('पेड छुट्टी (PH)', 'Paid Off (PH)');
  String get paidHolidayShort => t('पेड ऑफ', 'Paid Off');
  String get halfDay => t('आधा दिन (HD)', 'Half Day (HD)');
  String get absent => t('छुट्टी (A)', 'Absent (A)');
  String get bulkMarkTitle => t('एक साथ हाजिरी', 'Bulk Mark');
  String get onlyUnmarkedLabel =>
      t('केवल खाली दिन भरें', 'Only empty days');
  String get last7DaysLabel => t('पिछले 7 दिन', 'Last 7d');
  String get monthTillTodayLabel => t('1 से आज तक', '1st–Today');
  String get allSundaysLabel => t('सभी रविवार', 'All Sundays');
  String get sundayPaidOffTitle =>
      t('रविवार पेड छुट्टी (Paid Sunday)', 'Paid Sunday Off');
  String get sundayPaidOffSub => t('रविवार छुट्टी का पूरा पैसा मिलेगा; कंपनी ड्यूटी जाने पर पूरे घंटे OT जुड़ेंगे', 'Sundays pay full day rate; hours worked on Sunday count as OT');
  String get holidayDutyOtLabel => t('कंपनी ड्यूटी / ओवरटाइम (OT घंटे)', 'Holiday / Sunday Duty (OT hrs)');
  String get sundayPaidBanner => t('रविवार पेड छुट्टी: छुट्टी का बेस रेट मिलेगा, और कंपनी जाने के सभी घंटे OT में जुड़ेंगे।', 'Sunday Paid Off: base holiday rate is included; all hours worked add as OT.');
  String get autoPaidSunBadge =>
      t('ऑटो रविवार छुट्टी (PH)', 'Paid Sunday (PH)');
  String get teamContractorTitle =>
      t('ठेकेदार टीम रजिस्टर', 'Contractor Team');
  String get myLedgerLabel => t('मेरी बुक', 'My Book');
  String get addWorkerLabel => t('मजदूर जोड़ें', 'Add Worker');
  String get editWorkerLabel => t('मजदूर बदलें', 'Edit Worker');
  String get workerNameHint => t('जैसे: रमेश कुमार', 'e.g. Ramesh Kumar');
  String get workerRoleHint =>
      t('काम (जैसे: राजमिस्त्री)', 'Role (e.g. Mason / Helper)');
  String get totalPayrollLabel => t('कुल टीम पगार', 'Team Payroll');
  String get quickMarkToday =>
      t('आज की हाजिरी लगाएँ', 'Mark Today\'s Attendance');
  String get pendingTodayBadge => t('बाकी', 'Pending');
  String get statusLabel => t('हाजिरी स्टेटस', 'Attendance Status');
  String get liveReceiptTitle =>
      t('आज का कुल हिसाब (लाइव)', 'Live Day Calculation');
  String get filterAll => t('सभी', 'All');
  String get filterOt => 'OT';
  String get filterAdvance => t('खर्ची', 'Advance');
  String get filterPhotos => t('फोटो', 'Photos');
  String get otHoursLabel =>
      t('ओवरटाइम घंटे (OT)', 'Overtime Hours (OT)');
  String get customOtHint =>
      t('कस्टम घंटे (जैसे 2.5)', 'Custom hrs (e.g. 2.5)');
  String get noteLabel =>
      t('काम का नोट (वैकल्पिक)', 'Work Note (Optional)');
  String get noteHint =>
      t('जैसे: साइट B - शटरिंग काम', 'e.g. Site B - Shuttering work');
  String get photoProof =>
      t('फोटो प्रूफ (Timestamp)', 'Photo Proof (Timestamp)');
  String get takePhoto => t('कैमरा खोलें', 'Take Photo');
  String get fromGallery => t('गैलरी से चुनें', 'Gallery');
  String get processingPhoto =>
      t('फोटो पर तारीख छप रही है...', 'Stamping timestamp...');
  String get photoAdded =>
      t('तारीख और समय के साथ प्रूफ सेव हुआ', 'Timestamped proof saved');
  String get photoFailed =>
      t('फोटो सेव नहीं हो पाई', 'Could not save photo');
  String get monthLogTitle => t('इस महीने का रिकॉर्ड', 'This Month Log');
  String get noEntriesYet => t('अभी कोई हाजिरी नहीं है — ऊपर P / HD / PH दबाएँ।', 'No entries yet — tap P, HD or PH above.');
  String get clearEntry => t('रिकॉर्ड हटाएँ', 'Clear This Day');
  String get proofCountBadge => t('प्रूफ', 'Proof');

  String statusText(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => present,
    AttendanceStatus.paidHoliday => paidHoliday,
    AttendanceStatus.halfDay => halfDay,
    AttendanceStatus.absent => absent,
  };

  // Room Book Tab
  String get newRoom => t('नया रूम बनाएँ', 'New Room');
  String get createRoom => t('रूम बनाएँ', 'Create Room');
  String get roomNameLabel => t('रूम का नाम', 'Room Name');
  String get roomNameHint =>
      t('जैसे: नोएडा रूम - सेक्टर 62', 'e.g. Noida Room - Sector 62');
  String get membersLabel => t('सदस्य', 'Members');
  String get addMember => t('सदस्य जोड़ें', 'Add Member');
  String get memberNameHint => t('सदस्य का नाम', 'Member Name');
  String get memberPhoneHint =>
      t('मोबाइल नंबर (वैकल्पिक)', 'Phone (Optional)');
  String get totalSpend => t('कुल खर्चा', 'Total Spend');
  String get perPersonAvg => t('प्रति व्यक्ति', 'Per Person');
  String get expenseCount => t('एंट्री', 'Expenses');
  String get settlementTitle =>
      t('किसको कितना देना है', 'Settlement (Who Owes Whom)');
  String get allSettled => t('सब हिसाब बराबर है!', 'All Settled Up!');
  String get paidButton => t('चुकता / Paid', 'Paid');
  String get settledPaymentsTitle =>
      t('चुकता हो चुके भुगतान', 'Recorded Payments');
  String get undoLabel => t('वापस लें', 'Undo');
  String get selectAllLabel => t('सभी चुनें', 'Select All');
  String get clearAllLabel => t('हटाएँ', 'Clear');
  String get whatsappShareHisab =>
      t('WhatsApp पर भेजें', 'Share on WhatsApp');
  String get shareImageCard => t('इमेज कार्ड भेजें', 'Share Image Card');
  String get closeAndArchiveMonth =>
      t('महीना क्लोज़ करें', 'Close Month');
  String get closeArchiveConfirm => t('क्या इस रूम का चालू महीना हिस्ट्री में सेव करके नया महीना शुरू करें? (सभी सदस्य नए रूम में बने रहेंगे)', 'Archive this month\'s expenses to history and start a fresh month with the same members?');
  String get archivedHistory =>
      t('पुराना हिसाब (History)', 'Archived History');
  String get noArchivedRooms =>
      t('अभी कोई पुराना महीना आर्काइव नहीं है', 'No archived months yet');
  String get addExpense => t('खर्चा जोड़ें', 'Add Expense');
  String get editExpense => t('खर्चा बदलें', 'Edit Expense');
  String get itemNameLabel =>
      t('सामान / खर्चे का नाम', 'Item / Expense Name');
  String get itemNameHint =>
      t('जैसे: आटा, सब्ज़ी, रूम किराया', 'e.g. Ration, Sabzi, Rent');
  String get amountLabel => t('रकम (₹)', 'Amount (₹)');
  String get paidByLabel => t('किसने पैसे दिए', 'Paid By');
  String get splitAmongLabel => t('किसके बीच बंटेगा', 'Split Among');
  String get villageExcludeHint => t('जो सदस्य गांव गया हो उसे अनचेक करें', 'Uncheck any member who is away');
  String get billPhotoOptional =>
      t('बिल की फोटो (वैकल्पिक)', 'Bill Photo (Optional)');
  String get expensesFeedTitle => t('खर्चों की लिस्ट', 'Expenses List');
  String get noExpensesYet => t('अभी कोई खर्चा नहीं जुड़ा है। ऊपर "+ खर्चा जोड़ें" दबाएँ।', 'No expenses added yet. Tap "+ Add Expense" above.');
  String get noRoomYetTitle =>
      t('अपना पहला रूम बुक बनाएँ', 'Create Your First Room');
  String get noRoomYetSubtitle => t('रूममेट्स के साथ राशन, सब्ज़ी, गैस, बिजली और किराए का बराबर हिसाब रखें।', 'Track ration, vegetables, gas, electricity & rent with roommates automatically.');
  String get roomGuideStep1 =>
      t('1. रूम और रूममेट्स जोड़ें', '1. Create room & add roommates');
  String get roomGuideStep2 => t('2. राशन/खर्चा लिखें (गांव जाने वाले को छोड़ें)', '2. Log expenses (exclude anyone away)');
  String get roomGuideStep3 => t('3. जानें किसको कितना देना है व चुकता करें', '3. See exact transfers & settle up');
  String get switchRoom =>
      t('रूम बदलें / मैनेज करें', 'Switch / Manage Room');
  String get renameRoom => t('नाम बदलें', 'Rename Room');
  String get deleteRoom => t('रूम डिलीट करें', 'Delete Room');
  String get deleteRoomTitle =>
      t('रूम हमेशा के लिए डिलीट करें?', 'Delete Room Permanently?');
  String deleteRoomConfirm(String roomName, int expenseCount) => t('"$roomName" रूम, इसके सभी सदस्य और $expenseCount खर्चे हमेशा के लिए हट जाएंगे। इसे वापस नहीं लाया जा सकेगा।', 'Room "$roomName", all its members, and $expenseCount expenses will be permanently deleted. This cannot be undone.', 'Room "{0}", all its members, and {1} expenses will be permanently deleted. This cannot be undone.', [roomName, expenseCount]);
  String roomDeletedMsg(String roomName) =>
      t('"$roomName" रूम डिलीट हो गया', 'Deleted room "$roomName"', 'Deleted room "{0}"', [roomName]);
  String roomRenamedMsg(String roomName) =>
      t('रूम का नाम "$roomName" हो गया', 'Renamed room to "$roomName"', 'Renamed room to "{0}"', [roomName]);
  String get editMemberTitle =>
      t('सदस्य का नाम / नंबर बदलें', 'Edit Member');
  String memberUpdatedMsg(String name) =>
      t('"$name" अपडेट हो गया ✓', 'Updated "$name" ✓', 'Updated "{0}" ✓', [name]);
  String memberDeletedMsg(String name) =>
      t('"$name" रूम से हटा दिया गया', 'Removed "$name"', 'Removed "{0}"', [name]);
  String get deleteMemberTitle =>
      t('सदस्य हटाएँ?', 'Remove Member?');
  String deleteMemberSimpleConfirm(String name) => t('क्या "$name" को इस रूम से हमेशा के लिए हटाएँ?', 'Remove "$name" permanently from this room?', 'Remove "{0}" permanently from this room?', [name]);
  String deleteMemberLinkedConfirm(
    String name,
    int expCount,
    int setCount,
  ) => t('"$name" के साथ $expCount खर्चे${setCount > 0 ? ' और $setCount सेटलमेंट' : ''} जुड़े हैं।\n\n• निष्क्रिय: पुराना हिसाब सुरक्षित रहेगा।\n• हमेशा हटाएँ: डेटा हटकर बाकी लोगों में बराबर बंटेगा।', '"$name" has $expCount expense(s)${setCount > 0 ? ' & $setCount settlement(s)' : ''}.\n\n• Pause: Keeps old ledger intact.\n• Delete: Removes member & recalculates splits.', '"{0}" has {1} expense(s){2}.\n\n• Pause: Keeps old ledger intact.\n• Delete: Removes member & recalculates splits.', [name, expCount, setCount > 0 ? ' & $setCount settlement(s)' : '']);
  String get deactivateMemberBtn =>
      t('निष्क्रिय करें', 'Pause Instead');
  String get deleteForeverBtn =>
      t('हमेशा हटाएँ', 'Delete Forever');
  String get memberInactiveTag => t('निष्क्रिय', 'Paused');
  String get newRoomCodeTooltip =>
      t('नया 6-अंकों का कोड बनाएँ', 'Generate new invite code');
  String newRoomCodeMsg(String code) =>
      t('नया रूम कोड: $code', 'New room code: $code', 'New room code: {0}', [code]);
  String get addMemberFirstMsg =>
      t('पहले कम से कम 1 सदस्य जोड़ें', 'Add at least 1 member first');
  String get inviteCode => t('रूम कोड', 'Room Code');
  String get memberBalances => t('सदस्यों का बैलेंस', 'Member Balances');
  String get toReceive => t('लेना है', 'Gets');
  String get toPay => t('देना है', 'Owes');
  String get settledZero => t('बराबर', 'Settled');
  String get needAtLeastOneSplit =>
      t('कम से कम 1 सदस्य चुनें', 'Select at least 1 member to split');
  String get enterValidAmount =>
      t('सही रकम दर्ज करें', 'Enter a valid amount');
  String get enterItemName => t('सामान का नाम लिखें', 'Enter item name');

  String categoryLabel(ExpenseCategory cat) => switch (cat) {
    ExpenseCategory.ration => t('राशन', 'Ration'),
    ExpenseCategory.vegetables => t('सब्ज़ी', 'Sabzi'),
    ExpenseCategory.gas => t('गैस', 'Gas'),
    ExpenseCategory.electricity => t('बिजली', 'Electricity'),
    ExpenseCategory.rent => t('किराया', 'Rent'),
    ExpenseCategory.milk => t('दूध', 'Milk'),
    ExpenseCategory.water => t('पानी', 'Water'),
    ExpenseCategory.other => t('अन्य', 'Other'),
  };

  String owesSentence(String from, String to, String amountStr) =>
      t('$from ➔ $to को $amountStr देगा', '$from pays $to $amountStr', '{0} pays {1} {2}', [from, to, amountStr]);

  String splitBadge(int selected, int total) => selected == total
      ? t('सभी $total में बंटा', 'Split all ($total)', 'Split all ({0})', [total])
      : t('$selected/$total में बंटा', 'Split $selected/$total', 'Split {0}/{1}', [selected, total]);

  // Reports & Settings Tab
  String get settingsTitle => t('सेटिंग्स', 'Settings');
  String get reportsPageTitle => t('रिपोर्ट', 'Reports');
  String get consistencyLabel => t('हाजिरी दर', 'Attendance');
  String get currentStreakLabel => t('लगातार काम', 'Streak');
  String get bestStreakLabel => t('सर्वश्रेष्ठ', 'Best');
  String get heatmapTitle => t('हाजिरी हीटमैप', 'Activity Heatmap');
  String get netSavingsLabel => t('बचत (नेट)', 'Net Saved');
  String get avgPerDayLabel => t('औसत / दिन', 'Avg / Day');
  String get regularHoursLabel => t('नियमित घं', 'Shift Hrs');
  String get monthBreakdownTitle =>
      t('महीने का पूरा लेखा', 'Month Breakdown');
  String get period1M => t('1 माह', '1M');
  String get period3M => t('3 माह', '3M');
  String get period6M => t('6 माह', '6M');
  String get period1Y => t('1 साल', '1Y');
  String get chartTitle => t('कमाई बनाम खर्च', 'Cashflow Trend');
  String get chartLegendEarnings => t('कमाई', 'Earnings');
  String get chartLegendExpense => t('रूम खर्च', 'Room Spend');
  String get chartLegendAdvance => t('एडवांस', 'Advance');
  String get exportSectionTitle =>
      t('ठेकेदार और WhatsApp रिपोर्ट', 'Reports & Sharing');
  String get exportContractorPdf =>
      t('ठेकेदार के लिए PDF रिपोर्ट', 'Contractor Attendance PDF');
  String get shareSummaryCard =>
      t('हाजिरी WhatsApp इमेज कार्ड', 'Attendance WhatsApp Card');
  String get salarySettingsTitle =>
      t('सैलरी और रेट सेटअप', 'Salary & Rate Setup');
  String get appPreferencesTitle =>
      t('ऐप सेटिंग्स और सुरक्षा', 'Preferences & Security');
  String get languageLabel => t('ऐप की भाषा', 'App Language');
  String get currencyLabel => t('मुद्रा (करेंसी)', 'Currency');
  String get currencyPickTitle => t('अपनी करेंसी चुनें', 'Choose Your Currency');
  String get currencyHint => t(
    'आप जिस देश में कमाते हैं उसकी करेंसी चुनें। सिर्फ़ चिन्ह बदलता है — रकम नहीं बदलती।',
    'Pick the currency you are paid in. Only the symbol changes — amounts are not converted.',
  );
  /// Texts for the native home-screen widgets and app-icon shortcuts. Sent
  /// to Android with each widget sync; `{0}`… are filled in on the native side.
  Map<String, String> get widgetLabels => {
    'w_toast_p': t('आज की हाजिरी P (हाजिर) दर्ज ✓', 'Today marked Present (P) ✓'),
    'w_toast_hd': t('आज की हाजिरी HD (आधा दिन) दर्ज ✓', 'Today marked Half Day (HD) ✓'),
    'w_toast_ot': t('आज +1h OT जोड़ा गया (कुल {0}h) ✓', 'Added +1h OT today (Total {0}h) ✓'),
    'w_app_title': t('लेबर बुक', 'Lebar Book'),
    'w_today_p_ot': t('आज: P +{0}h', 'Today: P +{0}h'),
    'w_today_p': t('आज: हाजिर (P)', 'Today: Present (P)'),
    'w_today_hd_ot': t('आज: HD +{0}h', 'Today: HD +{0}h'),
    'w_today_hd': t('आज: आधा (HD)', 'Today: Half (HD)'),
    'w_today_ph': t('आज: पेड ऑफ', 'Today: Paid Off'),
    'w_today_a': t('आज: छुट्टी (A)', 'Today: Absent (A)'),
    'w_today_pending': t('आज: बाकी', 'Today: Pending'),
    'w_stats': t('{0} दिन • {1}h OT\nएडवांस {2}', '{0} Days • {1}h OT\nAdvance {2}'),
    'w_btn_p': t('P हाजिर', 'P Mark'),
    'w_btn_hd': t('HD आधा', 'HD Half'),
    'w_btn_proof': t('+ प्रूफ', '+ Proof'),
    'w_room_title': t('रूम बुक', 'Room Book'),
    'w_room_members': t('{0} सदस्य • {1} एंट्री', '{0} members • {1} items'),
    'w_room_create': t('नया रूम शुरू करें', 'Create a room group'),
    'w_room_per_person': t('{0} / जन', '{0} / head'),
    'w_room_hint': t('राशन, किराया व बिल बांटें', 'Split ration, rent & bills'),
    'w_room_settled': t('सब हिसाब बराबर है ✓', 'All settled up ✓'),
    'w_room_add': t('+ खर्चा जोड़ें', '+ Add Expense'),
    'w_room_open': t('हिसाब देखें', 'Open Room'),
    'sc_att_short': t('+ आज की हाजिरी', '+ Mark Today'),
    'sc_att_long': t('+ आज की हाजिरी / OT / प्रूफ', '+ Today Attendance & OT'),
    'sc_room_short': t('+ रूम खर्चा जोड़ें', '+ Room Expense'),
    'sc_room_long': t('रूम राशन, किराया या बिल लिखें', 'Add room ration or bill'),
    'sc_udhaar_short': t('+ उधार / खाता', '+ Udhaar Entry'),
    'sc_udhaar_long': t('लेबर या दोस्त का उधार लिखें', 'Record personal udhaar or advance notes'),
    'sc_check_short': t('खरीददारी चेकलिस्ट', 'Shopping List'),
    'sc_check_long': t('राशन व साइट सामान की लिस्ट बनाएँ', 'Manage shopping & site checklist'),
  };

  String get languageAndCurrency => t('भाषा और करेंसी', 'Language & Currency');
  String get themeLabel => t('थीम (डार्क / लाइट)', 'Theme');
  String get themeSystem => t('सिस्टम', 'System');
  String get themeDark => t('डार्क', 'Dark');
  String get themeLight => t('लाइट', 'Light');
  String get accentColorLabel => t('ऐप रंग', 'Accent Color');
  String get reminderTitle =>
      t('शाम हाजिरी रिमाइंडर', 'Daily Attendance Reminder');
  String get reminderSub =>
      t('बिना इंटरनेट ऑफ़लाइन अलर्ट', 'Offline evening alert');
  String get reminderNotifTitle =>
      t('लेबर बुक • आज की हाजिरी', 'Lebar Book • Daily Check-in');
  String get reminderNotifBody => t('आज की हाजिरी, OT और खर्ची दर्ज करना न भूलें।', 'Don\'t forget to mark today\'s attendance, OT & expenses.');
  String get testAlertLabel => t('टेस्ट', 'Test');
  String get appLockLabel =>
      t('फिंगरप्रिंट / पिन लॉक', 'Fingerprint / PIN Lock');
  String get appLockSub => t('ऐप खोलते समय लॉक सुरक्षा', 'Protect ledger with device lock or PIN');
  String get setPinTitle =>
      t('4-अंकों का पिन सेट करें', 'Set 4-Digit Backup PIN');
  String get enterPinTitle =>
      t('लेबर बुक अनलॉक करें', 'Unlock Lebar Book');
  String get wrongPin =>
      t('गलत पिन, फिर से प्रयास करें', 'Incorrect PIN, try again');
  String get unlockBiometric =>
      t('फिंगरप्रिंट से खोलें', 'Unlock with Biometric');
  String get backupTitle =>
      t('डेटा और फोटो बैकअप (.zip)', 'Backup & Restore (.zip)');
  String get exportBackup =>
      t('पूरा बैकअप (.zip) सेव/शेयर करें', 'Export Full Backup (.zip)');
  String get exportBackupSub => t('सारा डेटा + सभी प्रूफ और बिल की फोटो एक ज़िप फाइल में', 'All attendance, rooms & proof photos in one .zip');
  String get restoreBackup =>
      t('बैकअप (.zip) से रिस्टोर करें', 'Restore from Backup (.zip)');
  String get restoreBackupSub => t('पुरानी .zip बैकअप फाइल चुनकर डेटा वापस लाएँ', 'Import an exported .zip archive');
  String get restoreSuccess => t('बैकअप सफलतापूर्वक रिस्टोर हुआ!', 'Backup restored successfully!');
  String get restoreFailed =>
      t('बैकअप फाइल पढ़ी नहीं जा सकी', 'Could not restore backup file');
  String get backupExported =>
      t('बैकअप फाइल तैयार है', 'Backup archive ready');
  String get pdfGenerating =>
      t('PDF रिपोर्ट बन रही है...', 'Generating PDF report...');
  String get brandingFooter =>
      t('हिसाब बनाया गया: Lebar Book App से', 'Made with Lebar Book App');
  String get shareCardFooter => t('Lebar Book • Google Play पर फ्री डाउनलोड करें', 'Lebar Book • Free on Google Play');

  String versionFooter(String versionName) => t('Lebar Book v$versionName • 100% ऑफ़लाइन व सुरक्षित', 'Lebar Book v$versionName • 100% Offline & Private', 'Lebar Book v{0} • 100% Offline & Private', [versionName]);
  String get checkForUpdates =>
      t('नया अपडेट जांचें', 'Check for App Updates');
  String checkForUpdatesSub(String currentVersion) => t('मौजूदा वर्ज़न: v$currentVersion • Play Store से जांचें', 'Current version: v$currentVersion • Google Play Updates', 'Current version: v{0} • Google Play Updates', [currentVersion]);
  String get checkingUpdates =>
      t('अपडेट जांचा जा रहा है...', 'Checking for updates...');
  String get upToDateMsg => t('आपका ऐप पहले से लेटेस्ट Play Store वर्ज़न पर है!', 'You are already on the latest Play Store version!');
  String get updateCheckFailedMsg => t('Play Store अपडेट जांच नहीं हो सकी — इंटरनेट व Google Play जांचें।', 'Could not check Play Store updates — verify internet and Google Play.');
  String get updateAvailableTitle =>
      t('नया अपडेट ज़रूरी है!', 'Update Required!');
  String get updateReadyTitle =>
      t('अपडेट इंस्टॉल करने को तैयार!', 'Update Ready to Install!');
  String get mandatoryUpdateDesc => t('नए सुधार व सुरक्षा के लिए ऐप को आगे चलाने से पहले Google Play Store से अपडेट करना ज़रूरी है।', 'Please install the latest update from Google Play Store to continue using Lebar Book.');
  String get flexibleUpdateReadyDesc => t('नया अपडेट डाउनलोड हो चुका है। बदलाव लागू करने के लिए रीस्टार्ट दबाएँ।', 'The latest update has finished downloading. Tap below to restart and finish installing.');
  String get restartAndInstall =>
      t('रीस्टार्ट व इंस्टॉल करें', 'Restart & Install');
  String get updateNow => t('अभी अपडेट करें', 'Update Now');
  String get openPlayStoreLabel =>
      t('Play Store खोलें', 'Open Play Store');
  String get playSourceLabel => t('Google Play Store', 'Google Play Store');
  String get apkSourceLabel => t('डायरेक्ट APK इंस्टॉल', 'Direct APK Install');
  String get updateNotOwnedDesc => t('यह बिल्ड Google Play Store से डाउनलोड नहीं हुआ है — Play ऑटो-अपडेट सिर्फ Play Store वर्ज़न पर काम करता है।', 'This build was not installed from Google Play Store — Play auto-updates only run on Play Store installs.');
  String get updatePlayMissingDesc => t('इस फोन में Google Play Store उपलब्ध नहीं मिला। नीचे से लिंक खोलें या बाद में प्रयास करें।', 'Google Play Store could not be reached on this device. Open Play Store link below or retry.');
  String get retryCheckLabel => t('दोबारा जांचें', 'Retry');

  // Home Screen Widgets & App Icon Quick Actions
  String get widgetsSectionTitle => t('होम स्क्रीन विजेट व क्विक टूल्स', 'Home Widgets & Quick Actions');
  String get pinAttWidgetTitle =>
      t('हाजिरी व सैलरी विजेट जोड़ें', 'Add Attendance & Salary Widget');
  String get pinAttWidgetSub => t('होम स्क्रीन से 1-टैप P, HD, +1h OT और सैलरी देखें', 'Mark P, HD & +1h OT right from your home screen');
  String get pinRoomWidgetTitle =>
      t('रूम खर्च व हिसाब विजेट जोड़ें', 'Add Room Expense Widget');
  String get pinRoomWidgetSub => t('रूम का कुल खर्च व सेटलमेंट 1-टैप में देखें व जोड़ें', 'See room spend & add expenses directly from home screen');
  String get quickShortcutsInfoTitle => t('ऐप आइकन क्विक शॉर्टकट सक्रिय', 'App Icon Quick Shortcuts Active');
  String get quickShortcutsInfoSub => t('फोन की होम स्क्रीन पर ऐप आइकन को दबाकर रखें (Long Press) -> हाजिरी, खर्ची, रूम खर्चा व Widgets पाएं', 'Long-press app icon on home screen for instant Attendance, Advance, Room Expense & Widgets');
  String get pinWidgetSentMsg => t('विजेट जोड़ने का पॉपअप भेजा गया — Add / जोड़ें दबाएँ!', 'Widget pin prompt sent — tap Add on your home screen!');
  String get pinWidgetFallbackMsg => t('होम स्क्रीन पर Lebar Book आइकन को दबाकर रखें और Widgets चुनें।', 'Long-press the Lebar Book icon on your home screen and tap Widgets.');

  // Room Book QR Share, Scan & Wi-Fi/Hotspot 2-Way Sync
  String get scanRoomQr => t('QR स्कैन कर रूम जोड़ें', 'Scan Room QR');
  String get scanQrShort => t('QR स्कैन', 'Scan QR');
  String get qrShareAndSync =>
      t('QR शेयर व लाइव सिंक', 'Room QR & Live Sync');
  String get offlineQrTab => t('ऑफ़लाइन QR', 'Offline QR');
  String get liveWifiSyncTab =>
      t('लाइव सिंक (Wi-Fi/Hotspot)', 'Live Sync (Wi-Fi)');
  String get sendQrWhatsApp =>
      t('WhatsApp पर QR भेजें', 'Share QR Image');
  String get copySyncCode => t('कोड कॉपी करें', 'Copy Sync Code');
  String get codeCopiedMsg =>
      t('रूम सिंक कोड कॉपी हो गया ✓', 'Room sync code copied ✓');
  String get pickQrFromGallery =>
      t('गैलरी से QR फोटो चुनें', 'Pick QR Photo');
  String get pasteSyncCode => t('सिंक कोड पेस्ट करें', 'Paste Code');
  String get pasteCodeHint => t('LBROOM1:... या LBSYNC1:... कोड यहाँ पेस्ट करें', 'Paste LBROOM1:... or LBSYNC1:... code');
  String get applySyncCode =>
      t('डेटा जोड़ें / सिंक करें', 'Import & Sync');
  String get offlineQrHint => t('कोई भी रूममेट कैमरा से इस QR को स्कैन करे — सारा रूम व खर्चा बिना इंटरनेट उनके फोन में खुल जाएगा।', 'Roommates scan this QR to copy & merge all room members & expenses completely offline.');
  String get liveSyncGuide => t('दोनों फोन एक ही Wi-Fi या Hotspot से जोड़ें। स्कैन करते ही दोनों फोन के नए खर्चे आपस में बराबर हो जाएंगे।', 'Connect phones to the same Wi-Fi or Hotspot. Scanning merges expenses 2-way across both phones.');
  String get noWifiHotspotDetected => t('कोई सक्रिय Wi-Fi या Hotspot नेटवर्क नहीं मिला।', 'No active Wi-Fi or Hotspot network found.');
  String get wifiHotspotSteps => t('1. अपने फोन का Hotspot या Wi-Fi चालू करें\n2. रूममेट को उसी नेटवर्क से जोड़ें\n3. नीचे "दोबारा जांचें" दबाएँ', '1. Turn on Mobile Hotspot or Wi-Fi\n2. Connect roommates to the same network\n3. Tap Retry below');
  String get retryLabel => t('दोबारा जांचें', 'Retry');
  String get syncServerActive =>
      t('लाइव सिंक चालू है', 'Live Sync Active');
  String get syncingRoomData => t('रूममेट के फोन से डेटा सिंक हो रहा है...', 'Syncing room data with roommate...');
  String get invalidRoomQrMsg => t('यह मान्य Lebar Book रूम QR नहीं है', 'Not a valid Lebar Book room QR');
  String get liveSyncConnectFailed => t('रूममेट के फोन से कनेक्ट नहीं हो सका — एक ही Wi-Fi / Hotspot जांचें।', 'Could not connect — check both phones share Wi-Fi or Hotspot.');
  String get syncNowButton => t('सिंक', 'Sync');
  String get cameraScanHint => t('रूममेट के फोन पर दिख रहे QR कोड पर कैमरा रखें', 'Point camera at a roommate’s Room QR code');
  String get galleryNoQrFound => t('चुनी गई फोटो में कोई QR कोड नहीं मिला', 'No QR code found in selected image');

  String qrTruncatedNote(int shown, int total) => t('QR सीमा के कारण ताज़ा $shown/$total खर्चे शामिल हैं। पूरे डेटा के लिए लाइव सिंक या कोड कॉपी करें।', 'Showing latest $shown of $total expenses in QR. Use Live Sync or Copy Code for full history.', 'Showing latest {0} of {1} expenses in QR. Use Live Sync or Copy Code for full history.', [shown, total]);

  String roomMergedSuccess({
    required String roomName,
    required int addedExpenses,
    required int updatedExpenses,
    required int addedMembers,
    required int totalExpenses,
  }) {
    if (addedExpenses > 0 || updatedExpenses > 0) {
      return t(
        '"$roomName" सिंक हुआ: +$addedExpenses नए खर्चे, कुल $totalExpenses खर्चे ✓',
        '"$roomName" synced: +$addedExpenses new, $totalExpenses total expenses ✓',
        '"{0}" synced: +{1} new, {2} total expenses ✓',
        [roomName, addedExpenses, totalExpenses],
      );
    }
    if (addedMembers > 0) {
      return t(
        '"$roomName" सिंक हुआ: +$addedMembers नए सदस्य, कुल $totalExpenses खर्चे ✓',
        '"$roomName" synced: +$addedMembers new members, $totalExpenses expenses ✓',
        '"{0}" synced: +{1} new members, {2} expenses ✓',
        [roomName, addedMembers, totalExpenses],
      );
    }
    return t(
      '"$roomName" पहले से अप-टू-डेट है ($totalExpenses खर्चे) ✓',
      '"$roomName" already up to date ($totalExpenses expenses) ✓',
      '"{0}" already up to date ({1} expenses) ✓',
      [roomName, totalExpenses],
    );
  }

  // Daily Tools Hub: Udhaar Khata, Checklist & Personal Budget
  String get toolsTitle => t('टूल्स व बजट', 'Tools & Budget');
  String get toolsSubtitle => t('उधार · चेकलिस्ट · पर्सनल बजट', 'Udhaar · Checklist · Budget');
  String get udhaarTabLabel => t('उधार', 'Udhaar');
  String get checklistTabLabel => t('चेकलिस्ट', 'Checklist');
  String get budgetTabLabel => t('बजट', 'Budget');

  // Checklist
  String get checklistTitle =>
      t('खरीददारी चेकलिस्ट', 'Shopping Checklist');
  String get checklistEmpty => t('अभी लिस्ट खाली है — ऊपर सामान लिखें या त्वरित टैग दबाएँ।', 'Checklist is empty — add items above or tap quick picks.');
  String get itemTitleHint =>
      t('सामान (जैसे: आटा, सीमेंट)', 'Item (e.g. Atta, Cement)');
  String get qtyHint => t('मात्रा (2kg)', 'Qty (2kg)');
  String get estCostHint => t('₹ अनुमान', '₹ Est.');
  String get quickPicksLabel =>
      t('झटपट जोड़ें (1-टैप):', 'Quick Add Picks:');
  String get boughtLabel => t('खरीदा', 'Bought');
  String get estimatedLabel => t('अनुमान', 'Est.');
  String get clearDoneLabel => t('खरीदा साफ़', 'Clear Done');
  String get sendToRoomBookLabel =>
      t('रूम खर्चा में जोड़ें', 'Add to Room Book');
  String get sentToRoomSuccess => t('खरीदे गए सामान रूम बुक खर्चे में जुड़े ✓', 'Added bought items to Room Book ✓');
  String get shareChecklistLabel => t('शेयर करें', 'Share');
  String get pendingOnlyLabel => t('सिर्फ बाकी', 'Pending');
  String get allItemsLabel => t('सभी', 'All');
  String get shareCardImageLabel => t('पर्ची कार्ड', 'Card');
  String get shareTextLabel => t('टेक्स्ट', 'Text');
  String get copyListLabel => t('कॉपी', 'Copy');

  // Personal Budget Planner (concise icon-driven labels)
  String get budgetSafeTag => t('बजट में', 'On Track');
  String get budgetWarnTag => t('ध्यान दें', 'Near Cap');
  String get budgetOverTag => t('लिमिट पार', 'Over Cap');
  String get budgetRemainingLabel => t('बचा बजट', 'Remaining');
  String get budgetSpentLabel => t('कुल खर्च', 'Spent');
  String get budgetIncomeLabel => t('कुल कमाई', 'Income');
  String get budgetDailySafeLabel => t('दैनिक सीमा', 'Daily Safe');
  String get budgetCashSavedLabel => t('नेट बचत', 'Saved');
  String get budgetAddExpenseBtn => t('+ खर्च', '+ Expense');
  String get budgetAddIncomeBtn => t('+ आय', '+ Income');
  String get budgetSetupTitle => t('बजट सेटअप', 'Budget Setup');
  String get budgetLimitLabel => t('मासिक खर्च लिमिट (₹)', 'Monthly Cap (₹)');
  String get budgetSavingsTargetLabel => t('बचत लक्ष्य (₹)', 'Savings Goal (₹)');
  String get budgetSyncSalaryLabel => t('Lebar कमाई ऑटो-जोड़ें', 'Auto-sync Work Pay');
  String get budgetSyncRoomLabel => t('Room हिस्सा ऑटो-जोड़ें', 'Auto-sync Room Share');
  String get budgetWhoAmILabel => t('रूम में मेरा नाम', 'My Room Profile');
  String get budgetCategoryCapLabel => t('कैटेगरी लिमिट (₹)', 'Category Caps (₹)');
  String get budgetBreakdownTitle => t('खर्च ब्रेकडाउन', 'Spend Breakdown');
  String get budgetFixedBillsTitle => t('तय बिल / EMI', 'Fixed Bills');
  String get budgetAddBillBtn => t('+ बिल', '+ Bill');
  String get budgetPaidTag => t('पेड ✓', 'Paid ✓');
  String get budgetDueTag => t('बाकी', 'Due');
  String get budgetGoalsTitle => t('बचत गोल (गुल्लक)', 'Savings Goals');
  String get budgetAddGoalBtn => t('+ गोल', '+ Goal');
  String get budgetRecentTxTitle => t('लेन-देन लॉग', 'Transactions');
  String get budgetAutoTag => t('ऑटो', 'Auto');
  String get budgetTxTitleHint => t('विवरण (जैसे: सब्ज़ी, रिचार्ज)', 'Note (e.g. Ration)');
  String get budgetGoalTitleHint => t('लक्ष्य (जैसे: बाइक, इमरजेंसी)', 'Goal (e.g. Bike, Fund)');
  String get budgetBillTitleHint => t('बिल (जैसे: किराया, रिचार्ज)', 'Bill (e.g. Rent, WiFi)');
  String get budgetTargetLabel => t('लक्ष्य (₹)', 'Target (₹)');
  String get budgetSavedSoFarLabel => t('जमा (₹)', 'Saved (₹)');
  String get budgetDueDayLabel => t('तारीख', 'Day');
  String get budgetFilterExp => t('खर्च', 'Expense');
  String get budgetFilterInc => t('आय', 'Income');
  String get budgetEmptyTx => t('कोई एंट्री नहीं — "+ खर्च / + आय" दबाएँ', 'No entries yet');
  String get budgetEmptyBills => t('किराया या रिचार्ज जैसा बिल जोड़ें', 'Add rent or recurring bills');
  String get budgetEmptyGoals => t('नया बचत लक्ष्य जोड़ें', 'Create a savings goal');
  String get budgetCardTitle => t('पर्सनल बजट', 'Personal Budget');

  String budgetCatLabel(BudgetCategory cat) => switch (cat) {
    BudgetCategory.foodRation => t('राशन/खाना', 'Food'),
    BudgetCategory.rentRoom => t('कमरा/किराया', 'Room'),
    BudgetCategory.transport => t('यात्रा', 'Travel'),
    BudgetCategory.billsRecharge => t('बिल/रिचार्ज', 'Bills'),
    BudgetCategory.health => t('दवाई/सेहत', 'Health'),
    BudgetCategory.familyHome => t('परिवार/गांव', 'Family'),
    BudgetCategory.shopping => t('खरीदारी', 'Shop'),
    BudgetCategory.savings => t('बचत', 'Savings'),
    BudgetCategory.salary => t('वेतन', 'Salary'),
    BudgetCategory.extraIncome => t('अन्य आय', 'Bonus'),
    BudgetCategory.other => t('अन्य', 'Other'),
  };

  List<String> get checklistQuickPicks => [
    t('आटा', 'Atta'),
    t('चावल', 'Rice'),
    t('दाल', 'Dal'),
    t('सरसों तेल', 'Oil'),
    t('गैस', 'Gas'),
    t('सब्ज़ी', 'Vegetables'),
    t('दूध', 'Milk'),
    t('चाय-चीनी', 'Tea/Sugar'),
    t('सीमेंट', 'Cement'),
    t('कील/तार', 'Nails'),
  ];

  String checklistCatLabel(ChecklistCategory cat) => switch (cat) {
    ChecklistCategory.ration => t('राशन', 'Ration'),
    ChecklistCategory.vegetables => t('सब्ज़ी', 'Veg'),
    ChecklistCategory.siteTools => t('साइट सामान', 'Site'),
    ChecklistCategory.other => t('अन्य', 'Other'),
  };

  // Udhaar Khata
  String get udhaarTotalToGet => t('लेना है (+)', 'To Receive (+)');
  String get udhaarTotalToGive => t('देना है (−)', 'To Give (−)');
  String get udhaarGivenBtn => t('+ उधार दिया', '+ Gave Udhaar');
  String get udhaarReceivedBtn => t('+ जमा / मिला', '+ Got Money');
  String get udhaarGivenTag => t('दिया', 'Gave');
  String get udhaarReceivedTag => t('मिला', 'Got');
  String get udhaarWillGet => t('लेना है', 'Will Get');
  String get udhaarWillGive => t('देना है', 'Will Give');
  String get udhaarSettled => t('बराबर ✓', 'Settled ✓');
  String get udhaarEmptyTitle =>
      t('अभी कोई उधार खाता दर्ज नहीं है', 'No Udhaar ledger entries yet');
  String get udhaarEmptySub => t('किसी लेबर, दोस्त या दुकानदार को उधार दिया या लिया हो तो ऊपर "+ उधार दिया / मिला" से लिखें।', 'Record money lent or borrowed with workers, roommates or shops using the buttons above.');
  String get personNameLabel =>
      t('व्यक्ति / लेबर का नाम', 'Person / Worker Name');
  String get personNameHint =>
      t('जैसे: रमेश कुमार, किराना दुकान', 'e.g. Ramesh Kumar');
  String get quickPeopleLabel =>
      t('टीम / रूम / पुराने नाम:', 'Quick Contacts:');
  String get udhaarAmountLabel => t('रकम (₹)', 'Amount (₹)');
  String get udhaarNoteHint =>
      t('नोट (जैसे: दवाई, नाश्ता, एडवांस)', 'Note (e.g. food, advance)');
  String get udhaarSearchHint => t('नाम खोजें...', 'Search name...');
  String get filterToGet => t('लेना है', 'To Get');
  String get filterToGive => t('देना है', 'To Give');
  String get filterSettled => t('बराबर', 'Settled');
  String get settleFullBtn => t('चुकता (हिसाब बराबर)', 'Settle Full');
  String get settleConfirmMsg => t('क्या बचा हुआ पूरा बैलेंस चुकता दर्ज करके हिसाब 0 कर दें?', 'Record full clearing payment to settle this ledger to ₹0?');
  String get totalGivenLabel => t('कुल दिया', 'Total Given');
  String get totalReceivedLabel => t('कुल मिला', 'Total Got');
  String get entrySavedMsg => t('एंट्री सेव हो गई ✓', 'Entry saved ✓');

  // Support & Legal
  static const String supportEmail = 'contact@procsctools.in';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.procsctools.lebarbook';
  static const String supportUrl =
      'https://lebarbook.procsctools.in/support.html';
  static const String privacyUrl =
      'https://lebarbook.procsctools.in/privacy.html';
  static const String termsUrl = 'https://lebarbook.procsctools.in/terms.html';

  String get supportSectionTitle =>
      t('सहायता और कानूनी जानकारी', 'Support & Legal');
  String get rateAppTitle =>
      t('Play Store पर रेटिंग दें', 'Rate on Play Store');
  String get rateAppSub => t('ऐप पसंद आया? रिव्यू देकर मदद करें', 'Enjoying Lebar Book? Leave a quick rating');
  String get shareAppTitle =>
      t('मित्रों को ऐप शेयर करें', 'Share App with Friends');
  String get shareAppSub => t('रूममेट, वर्कर और ठेकेदार को Play Store लिंक भेजें', 'Invite roommates, coworkers & contractors');
  String get shareAppSheetDesc => t('QR स्कैन करवाएँ या सीधे WhatsApp से Play Store लिंक भेजें', 'Scan QR or send the Google Play link via WhatsApp');
  String get scanQrToDownloadHint => t('पास बैठे मित्र के फोन से QR स्कैन कर Play Store खोलें', 'Scan with a friend\'s camera to open Google Play');
  String get shareAudienceWorker =>
      t('सभी वर्कर', 'For Workers');
  String get shareAudienceRoommate =>
      t('रूममेट्स', 'Roommates');
  String get shareAudienceContractor =>
      t('ठेकेदार', 'Contractors');
  String get shareNowBtn =>
      t('WhatsApp / शेयर करें', 'Share on WhatsApp');
  String get copyLinkBtn =>
      t('लिंक कॉपी करें', 'Copy Link');
  String get reviewPopupTitle =>
      t('लेबर बुक कैसा लग रहा है?', 'Enjoying Lebar Book?');
  String get reviewPopupDesc => t('Play Store पर आपकी 1 रेटिंग से हम ऐप को हमेशा मुफ़्त और बेहतर बनाए रख पाते हैं।', 'Your quick rating on Google Play keeps Lebar Book free and improving.');
  String get reviewRateNowBtn =>
      t('Google Play पर रेटिंग दें', 'Rate on Google Play');
  String get reviewFeedbackBtn => t('सुझाव भेजें', 'Send Feedback');
  String get reviewLaterBtn => t('बाद में', 'Later');
  String get emailSupportTitle =>
      t('सपोर्ट ईमेल (Support)', 'Support Email');
  String get websiteSupportTitle =>
      t('सहायता और वेबसाइट (FAQ)', 'Help & Website');
  String get websiteSupportSub => 'lebarbook.procsctools.in/support.html';
  String get privacyPolicyTitle =>
      t('प्राइवेसी पॉलिसी', 'Privacy Policy');
  String get privacyPolicySub => 'lebarbook.procsctools.in/privacy.html';
  String get termsTitle => t('नियम और शर्तें', 'Terms of Use');
  String get termsSub => 'lebarbook.procsctools.in/terms.html';
  String linkCopiedMsg(String text) =>
      t('कॉपी किया गया: $text', 'Copied: $text', 'Copied: {0}', [text]);

  // Salary Payments & Carry-forward Ledger (पगार मिली / बाकी हिसाब)
  String get salaryLedgerTitle => t('पगार का हिसाब', 'Salary Account');
  String get ledgerOpeningLabel => t('पिछला बाकी', 'Previous Pending');
  String get ledgerOpeningExtraLabel =>
      t('पिछला ज़्यादा मिला', 'Previous Extra Paid');
  String get ledgerMonthNetLabel =>
      t('इस महीने की कमाई (खर्ची घटाकर)', 'This Month (after advance)');
  String ledgerPaidLabel(bool contractor) => contractor
      ? (t('पगार दी', 'Salary Paid'))
      : (t('पगार मिली', 'Salary Received'));
  String get ledgerClosingLabel => t('अभी बाकी', 'Still Pending');
  String get ledgerClosingExtraLabel =>
      t('ज़्यादा मिला (एडवांस)', 'Paid Extra (Advance)');
  String get ledgerSettledLabel => t('पूरा चुकता ✓', 'Fully Settled ✓');
  String addPaymentBtn(bool contractor) => contractor
      ? (t('+ पगार दी', '+ Paid Salary'))
      : (t('+ पगार मिली', '+ Got Salary'));
  String get ledgerSettleFullBtn => t('पूरा बाकी चुकता', 'Settle Full');
  String get paymentForMonthLabel =>
      t('किस महीने की पगार', 'Salary for Month');
  String get paymentDateLabel => t('पैसा मिलने की तारीख', 'Paid On');
  String get paymentAmountLabel => t('रकम (₹)', 'Amount (₹)');
  String get paymentNoteHint =>
      t('जैसे: नकद, UPI, बैंक', 'e.g. Cash, UPI, Bank');
  String get paymentAmountError =>
      t('सही रकम लिखें', 'Enter a valid amount');
  String get paymentSavedMsg => t('पगार दर्ज हो गई', 'Salary recorded');
  String get paymentDeletedMsg => t('एंट्री हटा दी', 'Entry deleted');
  String get deletePaymentConfirm =>
      t('यह पगार एंट्री हटानी है?', 'Delete this salary entry?');
  String get ledgerStartHint => t('जिस महीने आप पहली बार पगार दर्ज करेंगे, उसी से आगे का बाकी अपने आप जुड़ता जाएगा।', 'Pending balance carries forward from the first month you record a salary payment.');

  // Backup Reminder
  String lastBackupInfo(int days) => switch (days) {
    < 0 => t('अभी तक कोई बैकअप नहीं लिया', 'No backup taken yet'),
    0 => t('आखिरी बैकअप: आज', 'Last backup: today'),
    1 => t('आखिरी बैकअप: कल', 'Last backup: yesterday'),
    _ => t('आखिरी बैकअप: $days दिन पहले', 'Last backup: $days days ago', 'Last backup: {0} days ago', [days]),
  };
  String get backupReminderTitle =>
      t('अपना हिसाब सुरक्षित करें', 'Keep your records safe');
  String backupReminderBody(int days) => days < 0
      ? (t('फोन खोया या खराब हुआ तो सारी हाजिरी और फोटो चली जाएगी। बैकअप फाइल WhatsApp (खुद को) या Google Drive पर भेज दें।', 'If your phone is lost, all attendance & photos are gone. Send a backup to yourself on WhatsApp or Google Drive.'))
      : (t('$days दिन से बैकअप नहीं लिया। नया बैकअप WhatsApp (खुद को) या Google Drive पर भेज दें।', 'No backup for $days days. Send a fresh backup to WhatsApp (yourself) or Google Drive.', 'No backup for {0} days. Send a fresh backup to WhatsApp (yourself) or Google Drive.', [days]));
  String get backupNowBtn => t('अभी बैकअप लें', 'Backup Now');
  String get backupLaterBtn => t('3 दिन बाद', 'In 3 days');

  // Backup Password
  String get backupPasswordTitle =>
      t('बैकअप पर पासवर्ड', 'Backup Password');
  String get backupPasswordOnSub => t('चालू: बैकअप फाइल बिना पासवर्ड के नहीं खुलेगी', 'On: backup file needs this password to open');
  String get backupPasswordOffSub => t('बंद: कोई भी बैकअप फाइल खोलकर हिसाब और फोटो देख सकता है', 'Off: anyone with the file can see your records & photos');
  String get backupPasswordWarn => t('यह पासवर्ड कहीं लिखकर रखें। पासवर्ड भूल गए तो बैकअप फाइल कभी नहीं खुलेगी।', 'Write this password down. If you forget it, the backup can never be opened.');
  String get backupPasswordLabel => t('पासवर्ड', 'Password');
  String get backupPasswordAskTitle =>
      t('बैकअप का पासवर्ड डालें', 'Enter Backup Password');
  String get backupPasswordAskBody => t('यह बैकअप फाइल पासवर्ड से लॉक है।', 'This backup file is password protected.');
  String get backupPasswordWrong =>
      t('पासवर्ड गलत है, फिर से कोशिश करें', 'Wrong password, try again');
  String get backupPasswordEmpty =>
      t('पासवर्ड लिखें', 'Enter the password');
  String get backupPasswordTooShort =>
      t('कम से कम 4 अक्षर/अंक रखें', 'Use at least 4 characters');
  String get backupPasswordRemoveBtn =>
      t('पासवर्ड हटाएँ', 'Remove');
  String get backupPasswordSavedMsg => t('अब हर बैकअप पासवर्ड से लॉक होगा', 'Backups will now be password protected');
  String get backupPasswordRemovedMsg =>
      t('बैकअप पासवर्ड हटा दिया', 'Backup password removed');

  // Voice Entry (बोलकर हाजिरी)
  String get voiceTooltip => t('बोलकर एंट्री करें', 'Voice entry');
  String get voicePrompt => t('बोलें: "आज हाजिर, 2 घंटे ओवरटाइम, 500 खर्ची"', 'Say: "Present, 2 hours overtime, 500 advance"');
  String get voiceConfirmTitle =>
      t('आज की एंट्री सही है?', "Save today's entry?");
  String voiceNotUnderstood(String heard) => t('समझ नहीं आया: "$heard"। "हाजिर", "2 घंटे ओवरटाइम" या "500 खर्ची" जैसा बोलें।', 'Could not understand: "$heard". Try "present", "2 hours overtime" or "500 advance".', 'Could not understand: "{0}". Try "present", "2 hours overtime" or "500 advance".', [heard]);
  String get voiceUnavailable => t('इस फोन में बोलकर लिखने की सुविधा (Google) नहीं मिली', 'Speech recognition (Google) is not available on this phone');

  // Attendance Match (ठेकेदार ↔ मज़दूर हाजिरी मिलान)
  String get matchTitle => t('हाजिरी मिलान (QR)', 'Match Attendance (QR)');
  String get matchSubtitle => t('ठेकेदार और मज़दूर अपनी-अपनी हाजिरी मिलाएँ, ताकि महीने के अंत में झगड़ा न हो।', 'Contractor & worker compare records to avoid month-end disputes.');
  String get matchBtn => t('मिलान', 'Match');
  String get matchShowMine => t('मेरा QR', 'My QR');
  String get matchScanOther => t('स्कैन करके मिलाएँ', 'Scan & Compare');
  String get matchDaysWord => t('दिन', 'days');
  String get matchShowHint => t('सामने वाला अपने Lebar Book में "स्कैन करके मिलाएँ" से इसे स्कैन करे।', 'The other person scans this from "Scan & Compare" in their Lebar Book.');
  String get matchShareCodeBtn =>
      t('कोड WhatsApp पर भेजें', 'Send code on WhatsApp');
  String matchShareText(String name, String month) => t('Lebar Book हाजिरी: $name • $month\nLebar Book में "हाजिरी मिलान" → "स्कैन करके मिलाएँ" → "कोड पेस्ट करें" में यह कोड डालें:', 'Lebar Book attendance: $name • $month\nIn Lebar Book open "Match Attendance" → "Scan & Compare" → paste this code:', 'Lebar Book attendance: {0} • {1}\nIn Lebar Book open "Match Attendance" → "Scan & Compare" → paste this code:', [name, month]);
  String matchScanHint(String ledger) => t('आपका "$ledger" वाला हिसाब मिलाया जाएगा। दूसरा मज़दूर चुनना हो तो पहले उसे ऊपर से चुनें।', 'Your "$ledger" ledger will be compared. Switch worker first if needed.', 'Your "{0}" ledger will be compared. Switch worker first if needed.', [ledger]);
  String get matchCompareBtn => t('मिलाएँ', 'Compare');
  String get matchInvalidCode => t('यह Lebar Book का हाजिरी QR/कोड नहीं है', 'Not a Lebar Book attendance QR/code');
  String matchAllGood(int days) => t('सब मेल खाता है ✓ ($days दिन)', 'Everything matches ✓ ($days days)', 'Everything matches ✓ ({0} days)', [days]);
  String matchSomeDiff(int diff, int same) => t('$diff दिन में फ़र्क है, $same दिन मेल खाते हैं', '$diff days differ, $same days match', '{0} days differ, {1} days match', [diff, same]);
  String get matchMineLabel => t('मेरा', 'Mine');
  String get matchTheirsLabel => t('उनका', 'Theirs');
  String get matchNotMarked => t('दर्ज नहीं', 'Not marked');
  String get matchScanAgain => t('फिर से स्कैन करें', 'Scan again');
}
