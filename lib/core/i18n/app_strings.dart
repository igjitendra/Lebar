import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';

class AppStrings {
  const AppStrings({required this.hindi});

  final bool hindi;

  factory AppStrings.fromCode(String code) =>
      AppStrings(hindi: code.toLowerCase().startsWith('hi'));

  String get appTitle => hindi ? 'लेबर बुक' : 'Lebar Book';

  // Tabs
  String get tabLebarBook => hindi ? 'लेबर बुक' : 'Lebar Book';
  String get tabRoomBook => hindi ? 'रूम बुक' : 'Room Book';
  String get tabTools => hindi ? 'टूल्स' : 'Tools';
  String get tabReports => hindi ? 'रिपोर्ट' : 'Reports';

  // Common
  String get save => hindi ? 'सेव करें' : 'Save';
  String get cancel => hindi ? 'रद्द करें' : 'Cancel';
  String get delete => hindi ? 'हटाएँ' : 'Delete';
  String get edit => hindi ? 'बदलें' : 'Edit';
  String get add => hindi ? 'जोड़ें' : 'Add';
  String get clear => hindi ? 'साफ़ करें' : 'Clear';
  String get close => hindi ? 'बंद करें' : 'Close';
  String get confirm => hindi ? 'पक्का करें' : 'Confirm';
  String get today => hindi ? 'आज' : 'Today';
  String get optional => hindi ? 'वैकल्पिक' : 'Optional';
  String get done => hindi ? 'हो गया' : 'Done';
  String get share => hindi ? 'शेयर करें' : 'Share';
  String get ok => hindi ? 'ठीक है' : 'OK';
  String get next => hindi ? 'आगे बढ़ें' : 'Next';

  // Onboarding (4-Step Flow)
  String get onbKicker =>
      hindi ? 'आपका डिजिटल हाजिरी रजिस्टर' : 'YOUR OFFLINE WORK LEDGER';
  String get welcomeTitle => hindi ? 'लेबर बुक' : 'Lebar Book';
  String get welcomeSubtitle => hindi
      ? 'हाजिरी, ओवरटाइम और रूम खर्च का पक्का हिसाब।'
      : 'Attendance, overtime, proofs & room expenses.';
  String get onbFreeTitle =>
      hindi ? '100% फ्री, कोई सब्सक्रिप्शन नहीं' : '100% Free, No Subscription';
  String get onbFreeBody => hindi
      ? 'सभी कोर फीचर्स बिना किसी मासिक चार्ज के'
      : 'Core features unlocked without subscriptions';
  String get onbOfflineTitle =>
      hindi ? '100% ऑफ़लाइन और प्राइवेट' : '100% Offline & Private';
  String get onbOfflineBody => hindi
      ? 'बिना इंटरनेट भी चले, सारा डेटा फोन में'
      : 'Works offline, saved on phone';
  String get onbBackupTitle =>
      hindi ? 'बैकअप और PDF शेयर' : 'Backup & PDF Share';
  String get onbBackupBody => hindi
      ? 'ठेकेदार को WhatsApp पर प्रूफ रिपोर्ट भेजें'
      : 'Share timestamped PDFs on WhatsApp';

  String onbStepLabel(int step, int total) =>
      hindi ? 'स्टेप $step / $total' : 'STEP $step OF $total';

  String get onbStep1Title => hindi
      ? 'हाजिरी, OT और पक्का फोटो प्रूफ'
      : '1-Tap Attendance & Photo Proof';
  String get onbStep1Body => hindi
      ? '1 टैप में हाजिरी लगाएँ — फोटो पर तारीख व समय खुद छपता है।'
      : '1-tap attendance with auto date-time photo proofs.';

  String get onbStep2Title => hindi
      ? 'रूम का राशन और किराया, बराबर हिसाब'
      : 'Smart Room Expense Auto-Split';
  String get onbStep2Body => hindi
      ? 'राशन-किराया ऑटो बंटे — कौन किसको देगा तुरंत जानें।'
      : 'Split ration & rent fairly, settle in 1 tap.';

  String get onbStep3Title =>
      hindi ? 'अपनी दिहाड़ी या सैलरी सेट करें' : 'Set Your Wage & OT Rate';
  String get onbStep3Body =>
      hindi ? 'सेटिंग्स से कभी भी बदलें।' : 'Update anytime in Settings.';

  String get yourNameLabel =>
      hindi ? 'आपका नाम (वैकल्पिक)' : 'Your Name (Optional)';
  String get yourNameHint => hindi ? 'जैसे: राहुल कुमार' : 'e.g. Rahul Kumar';
  String get salaryModeTitle =>
      hindi ? 'सैलरी का तरीका चुनें' : 'Select Salary Mode';
  String get startApp => hindi ? 'लेबर बुक शुरू करें' : 'Start Lebar Book';
  String get skipForNow => hindi ? 'अभी छोड़ें' : 'Skip';

  String onbLiveExample(String formattedTotal) => hindi
      ? 'उदाहरण (26 दिन + 10h OT): $formattedTotal'
      : 'Example (26d + 10h OT): $formattedTotal';

  // Wage & Salary
  String get dailyWageShort => hindi ? 'दिहाड़ी' : 'Daily';
  String get monthlySalaryShort => hindi ? 'मासिक' : 'Monthly';
  String get dailyRateLabel =>
      hindi ? 'रोज़ की दिहाड़ी (₹)' : 'Daily Wage Rate (₹)';
  String get monthlyRateLabel =>
      hindi ? 'महीने की सैलरी (₹)' : 'Monthly Salary (₹)';
  String get otRateLabel =>
      hindi ? 'ओवरटाइम रेट (₹ / घंटा)' : 'OT Rate (₹ / Hour)';
  String get otModeTitle =>
      hindi ? 'ओवरटाइम (OT) हिसाब का तरीका' : 'Overtime (OT) Calculation Mode';
  String get shiftHoursLabel =>
      hindi ? 'सामान्य ड्यूटी घंटे (Shift)' : 'Normal Duty Shift Hours';

  String otModeLabel(OtRateMode mode) => switch (mode) {
    OtRateMode.fixedHourly => hindi ? 'फिक्स ₹/घंटा' : 'Fixed ₹/hr',
    OtRateMode.single1x => hindi ? '1x सामान्य' : '1x Single',
    OtRateMode.oneAndHalf15x => hindi ? '1.5x रेट' : '1.5x Rate',
    OtRateMode.double2x => hindi ? '2x डबल OT' : '2x Double',
  };

  String get applyRateToMonthTitle => hindi
      ? 'इस महीने की पुरानी एंट्रीज़ अपडेट करें'
      : 'Apply new rate to this month\'s entries';
  String applyRateToMonthSub(String monthLabel, int count) => hindi
      ? '$monthLabel की $count दर्ज हाजिरी नए रेट से जुड़ेंगी'
      : 'Recalculate $count saved days in $monthLabel with this rate';
  String ratesUpdatedToast(int count) => hindi
      ? '$count दिनों की कमाई नए रेट पर अपडेट हुई'
      : 'Updated rates for $count entries';

  String get monthlyDaysBasis =>
      hindi ? 'मासिक दिन गणना' : 'Monthly Days Basis';
  String get basisCalendar =>
      hindi ? 'महीने के दिन (28–31)' : 'Calendar Days (28–31)';
  String get basis26 => hindi ? '26 काम के दिन' : '26 Working Days';
  String get basis30 => hindi ? '30 दिन फिक्स' : '30 Fixed Days';

  String wageBasisLabel(MonthlyBasis basis) => switch (basis) {
    MonthlyBasis.calendarDays => basisCalendar,
    MonthlyBasis.fixed26 => basis26,
    MonthlyBasis.fixed30 => basis30,
  };

  // Lebar Book Tab
  String get netPayable => hindi ? 'बकाया सैलरी' : 'Net Payable';
  String get totalEarned => hindi ? 'कुल कमाई' : 'Gross Earned';
  String get basePayLabel => hindi ? 'बेस कमाई' : 'Base Pay';
  String get otPayLabel => hindi ? 'ओवरटाइम' : 'OT Pay';
  String get daysWorked => hindi ? 'दिन' : 'Days';
  String get overtime => hindi ? 'ओवरटाइम' : 'Overtime';
  String get advance => hindi ? 'एडवांस' : 'Advance';
  String get advanceKharchi =>
      hindi ? 'खर्ची / एडवांस (₹)' : 'Kharchi / Advance (₹)';
  String get present => hindi ? 'हाजिर (P)' : 'Present (P)';
  String get paidHoliday => hindi ? 'पेड छुट्टी (PH)' : 'Paid Off (PH)';
  String get paidHolidayShort => hindi ? 'पेड ऑफ' : 'Paid Off';
  String get halfDay => hindi ? 'आधा दिन (HD)' : 'Half Day (HD)';
  String get absent => hindi ? 'छुट्टी (A)' : 'Absent (A)';
  String get bulkMarkTitle => hindi ? 'एक साथ हाजिरी' : 'Bulk Mark';
  String get onlyUnmarkedLabel =>
      hindi ? 'केवल खाली दिन भरें' : 'Only empty days';
  String get last7DaysLabel => hindi ? 'पिछले 7 दिन' : 'Last 7d';
  String get monthTillTodayLabel => hindi ? '1 से आज तक' : '1st–Today';
  String get allSundaysLabel => hindi ? 'सभी रविवार' : 'All Sundays';
  String get sundayPaidOffTitle =>
      hindi ? 'रविवार पेड छुट्टी (Paid Sunday)' : 'Paid Sunday Off';
  String get sundayPaidOffSub => hindi
      ? 'रविवार छुट्टी का पूरा पैसा मिलेगा; कंपनी ड्यूटी जाने पर पूरे घंटे OT जुड़ेंगे'
      : 'Sundays pay full day rate; hours worked on Sunday count as OT';
  String get holidayDutyOtLabel => hindi
      ? 'कंपनी ड्यूटी / ओवरटाइम (OT घंटे)'
      : 'Holiday / Sunday Duty (OT hrs)';
  String get sundayPaidBanner => hindi
      ? 'रविवार पेड छुट्टी: छुट्टी का बेस रेट मिलेगा, और कंपनी जाने के सभी घंटे OT में जुड़ेंगे।'
      : 'Sunday Paid Off: base holiday rate is included; all hours worked add as OT.';
  String get autoPaidSunBadge =>
      hindi ? 'ऑटो रविवार छुट्टी (PH)' : 'Paid Sunday (PH)';
  String get teamContractorTitle =>
      hindi ? 'ठेकेदार टीम रजिस्टर' : 'Contractor Team';
  String get myLedgerLabel => hindi ? 'मेरी बुक' : 'My Book';
  String get addWorkerLabel => hindi ? 'मजदूर जोड़ें' : 'Add Worker';
  String get editWorkerLabel => hindi ? 'मजदूर बदलें' : 'Edit Worker';
  String get workerNameHint => hindi ? 'जैसे: रमेश कुमार' : 'e.g. Ramesh Kumar';
  String get workerRoleHint =>
      hindi ? 'काम (जैसे: राजमिस्त्री)' : 'Role (e.g. Mason / Helper)';
  String get totalPayrollLabel => hindi ? 'कुल टीम पगार' : 'Team Payroll';
  String get quickMarkToday =>
      hindi ? 'आज की हाजिरी लगाएँ' : 'Mark Today\'s Attendance';
  String get pendingTodayBadge => hindi ? 'बाकी' : 'Pending';
  String get statusLabel => hindi ? 'हाजिरी स्टेटस' : 'Attendance Status';
  String get liveReceiptTitle =>
      hindi ? 'आज का कुल हिसाब (लाइव)' : 'Live Day Calculation';
  String get filterAll => hindi ? 'सभी' : 'All';
  String get filterOt => 'OT';
  String get filterAdvance => hindi ? 'खर्ची' : 'Advance';
  String get filterPhotos => hindi ? 'फोटो' : 'Photos';
  String get otHoursLabel =>
      hindi ? 'ओवरटाइम घंटे (OT)' : 'Overtime Hours (OT)';
  String get customOtHint =>
      hindi ? 'कस्टम घंटे (जैसे 2.5)' : 'Custom hrs (e.g. 2.5)';
  String get noteLabel =>
      hindi ? 'काम का नोट (वैकल्पिक)' : 'Work Note (Optional)';
  String get noteHint =>
      hindi ? 'जैसे: साइट B - शटरिंग काम' : 'e.g. Site B - Shuttering work';
  String get photoProof =>
      hindi ? 'फोटो प्रूफ (Timestamp)' : 'Photo Proof (Timestamp)';
  String get takePhoto => hindi ? 'कैमरा खोलें' : 'Take Photo';
  String get fromGallery => hindi ? 'गैलरी से चुनें' : 'Gallery';
  String get processingPhoto =>
      hindi ? 'फोटो पर तारीख छप रही है...' : 'Stamping timestamp...';
  String get photoAdded =>
      hindi ? 'तारीख और समय के साथ प्रूफ सेव हुआ' : 'Timestamped proof saved';
  String get photoFailed =>
      hindi ? 'फोटो सेव नहीं हो पाई' : 'Could not save photo';
  String get monthLogTitle => hindi ? 'इस महीने का रिकॉर्ड' : 'This Month Log';
  String get noEntriesYet => hindi
      ? 'अभी कोई हाजिरी नहीं है — ऊपर P / HD / PH दबाएँ।'
      : 'No entries yet — tap P, HD or PH above.';
  String get clearEntry => hindi ? 'रिकॉर्ड हटाएँ' : 'Clear This Day';
  String get proofCountBadge => hindi ? 'प्रूफ' : 'Proof';

  String statusText(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => present,
    AttendanceStatus.paidHoliday => paidHoliday,
    AttendanceStatus.halfDay => halfDay,
    AttendanceStatus.absent => absent,
  };

  // Room Book Tab
  String get newRoom => hindi ? 'नया रूम बनाएँ' : 'New Room';
  String get createRoom => hindi ? 'रूम बनाएँ' : 'Create Room';
  String get roomNameLabel => hindi ? 'रूम का नाम' : 'Room Name';
  String get roomNameHint =>
      hindi ? 'जैसे: नोएडा रूम - सेक्टर 62' : 'e.g. Noida Room - Sector 62';
  String get membersLabel => hindi ? 'सदस्य' : 'Members';
  String get addMember => hindi ? 'सदस्य जोड़ें' : 'Add Member';
  String get memberNameHint => hindi ? 'सदस्य का नाम' : 'Member Name';
  String get memberPhoneHint =>
      hindi ? 'मोबाइल नंबर (वैकल्पिक)' : 'Phone (Optional)';
  String get totalSpend => hindi ? 'कुल खर्चा' : 'Total Spend';
  String get perPersonAvg => hindi ? 'प्रति व्यक्ति' : 'Per Person';
  String get expenseCount => hindi ? 'एंट्री' : 'Expenses';
  String get settlementTitle =>
      hindi ? 'किसको कितना देना है' : 'Settlement (Who Owes Whom)';
  String get allSettled => hindi ? 'सब हिसाब बराबर है!' : 'All Settled Up!';
  String get paidButton => hindi ? 'चुकता / Paid' : 'Paid';
  String get settledPaymentsTitle =>
      hindi ? 'चुकता हो चुके भुगतान' : 'Recorded Payments';
  String get undoLabel => hindi ? 'वापस लें' : 'Undo';
  String get selectAllLabel => hindi ? 'सभी चुनें' : 'Select All';
  String get clearAllLabel => hindi ? 'हटाएँ' : 'Clear';
  String get whatsappShareHisab =>
      hindi ? 'WhatsApp पर भेजें' : 'Share on WhatsApp';
  String get shareImageCard => hindi ? 'इमेज कार्ड भेजें' : 'Share Image Card';
  String get closeAndArchiveMonth =>
      hindi ? 'महीना क्लोज़ करें' : 'Close Month';
  String get closeArchiveConfirm => hindi
      ? 'क्या इस रूम का चालू महीना हिस्ट्री में सेव करके नया महीना शुरू करें? (सभी सदस्य नए रूम में बने रहेंगे)'
      : 'Archive this month\'s expenses to history and start a fresh month with the same members?';
  String get archivedHistory =>
      hindi ? 'पुराना हिसाब (History)' : 'Archived History';
  String get noArchivedRooms =>
      hindi ? 'अभी कोई पुराना महीना आर्काइव नहीं है' : 'No archived months yet';
  String get addExpense => hindi ? 'खर्चा जोड़ें' : 'Add Expense';
  String get editExpense => hindi ? 'खर्चा बदलें' : 'Edit Expense';
  String get itemNameLabel =>
      hindi ? 'सामान / खर्चे का नाम' : 'Item / Expense Name';
  String get itemNameHint =>
      hindi ? 'जैसे: आटा, सब्ज़ी, रूम किराया' : 'e.g. Ration, Sabzi, Rent';
  String get amountLabel => hindi ? 'रकम (₹)' : 'Amount (₹)';
  String get paidByLabel => hindi ? 'किसने पैसे दिए' : 'Paid By';
  String get splitAmongLabel => hindi ? 'किसके बीच बंटेगा' : 'Split Among';
  String get villageExcludeHint => hindi
      ? 'जो सदस्य गांव गया हो उसे अनचेक करें'
      : 'Uncheck any member who is away';
  String get billPhotoOptional =>
      hindi ? 'बिल की फोटो (वैकल्पिक)' : 'Bill Photo (Optional)';
  String get expensesFeedTitle => hindi ? 'खर्चों की लिस्ट' : 'Expenses List';
  String get noExpensesYet => hindi
      ? 'अभी कोई खर्चा नहीं जुड़ा है। ऊपर "+ खर्चा जोड़ें" दबाएँ।'
      : 'No expenses added yet. Tap "+ Add Expense" above.';
  String get noRoomYetTitle =>
      hindi ? 'अपना पहला रूम बुक बनाएँ' : 'Create Your First Room';
  String get noRoomYetSubtitle => hindi
      ? 'रूममेट्स के साथ राशन, सब्ज़ी, गैस, बिजली और किराए का बराबर हिसाब रखें।'
      : 'Track ration, vegetables, gas, electricity & rent with roommates automatically.';
  String get roomGuideStep1 =>
      hindi ? '1. रूम और रूममेट्स जोड़ें' : '1. Create room & add roommates';
  String get roomGuideStep2 => hindi
      ? '2. राशन/खर्चा लिखें (गांव जाने वाले को छोड़ें)'
      : '2. Log expenses (exclude anyone away)';
  String get roomGuideStep3 => hindi
      ? '3. जानें किसको कितना देना है व चुकता करें'
      : '3. See exact transfers & settle up';
  String get switchRoom =>
      hindi ? 'रूम बदलें / मैनेज करें' : 'Switch / Manage Room';
  String get renameRoom => hindi ? 'नाम बदलें' : 'Rename Room';
  String get deleteRoom => hindi ? 'रूम डिलीट करें' : 'Delete Room';
  String get deleteRoomTitle =>
      hindi ? 'रूम हमेशा के लिए डिलीट करें?' : 'Delete Room Permanently?';
  String deleteRoomConfirm(String roomName, int expenseCount) => hindi
      ? '"$roomName" रूम, इसके सभी सदस्य और $expenseCount खर्चे हमेशा के लिए हट जाएंगे। इसे वापस नहीं लाया जा सकेगा।'
      : 'Room "$roomName", all its members, and $expenseCount expenses will be permanently deleted. This cannot be undone.';
  String roomDeletedMsg(String roomName) =>
      hindi ? '"$roomName" रूम डिलीट हो गया' : 'Deleted room "$roomName"';
  String roomRenamedMsg(String roomName) =>
      hindi ? 'रूम का नाम "$roomName" हो गया' : 'Renamed room to "$roomName"';
  String get editMemberTitle =>
      hindi ? 'सदस्य का नाम / नंबर बदलें' : 'Edit Member';
  String memberUpdatedMsg(String name) =>
      hindi ? '"$name" अपडेट हो गया ✓' : 'Updated "$name" ✓';
  String memberDeletedMsg(String name) =>
      hindi ? '"$name" रूम से हटा दिया गया' : 'Removed "$name"';
  String get deleteMemberTitle =>
      hindi ? 'सदस्य हटाएँ?' : 'Remove Member?';
  String deleteMemberSimpleConfirm(String name) => hindi
      ? 'क्या "$name" को इस रूम से हमेशा के लिए हटाएँ?'
      : 'Remove "$name" permanently from this room?';
  String deleteMemberLinkedConfirm(
    String name,
    int expCount,
    int setCount,
  ) => hindi
      ? '"$name" के साथ $expCount खर्चे${setCount > 0 ? ' और $setCount सेटलमेंट' : ''} जुड़े हैं।\n\n• निष्क्रिय: पुराना हिसाब सुरक्षित रहेगा।\n• हमेशा हटाएँ: डेटा हटकर बाकी लोगों में बराबर बंटेगा।'
      : '"$name" has $expCount expense(s)${setCount > 0 ? ' & $setCount settlement(s)' : ''}.\n\n• Pause: Keeps old ledger intact.\n• Delete: Removes member & recalculates splits.';
  String get deactivateMemberBtn =>
      hindi ? 'निष्क्रिय करें' : 'Pause Instead';
  String get deleteForeverBtn =>
      hindi ? 'हमेशा हटाएँ' : 'Delete Forever';
  String get memberInactiveTag => hindi ? 'निष्क्रिय' : 'Paused';
  String get newRoomCodeTooltip =>
      hindi ? 'नया 6-अंकों का कोड बनाएँ' : 'Generate new invite code';
  String newRoomCodeMsg(String code) =>
      hindi ? 'नया रूम कोड: $code' : 'New room code: $code';
  String get addMemberFirstMsg =>
      hindi ? 'पहले कम से कम 1 सदस्य जोड़ें' : 'Add at least 1 member first';
  String get inviteCode => hindi ? 'रूम कोड' : 'Room Code';
  String get memberBalances => hindi ? 'सदस्यों का बैलेंस' : 'Member Balances';
  String get toReceive => hindi ? 'लेना है' : 'Gets';
  String get toPay => hindi ? 'देना है' : 'Owes';
  String get settledZero => hindi ? 'बराबर' : 'Settled';
  String get needAtLeastOneSplit =>
      hindi ? 'कम से कम 1 सदस्य चुनें' : 'Select at least 1 member to split';
  String get enterValidAmount =>
      hindi ? 'सही रकम दर्ज करें' : 'Enter a valid amount';
  String get enterItemName => hindi ? 'सामान का नाम लिखें' : 'Enter item name';

  String categoryLabel(ExpenseCategory cat) => switch (cat) {
    ExpenseCategory.ration => hindi ? 'राशन' : 'Ration',
    ExpenseCategory.vegetables => hindi ? 'सब्ज़ी' : 'Sabzi',
    ExpenseCategory.gas => hindi ? 'गैस' : 'Gas',
    ExpenseCategory.electricity => hindi ? 'बिजली' : 'Electricity',
    ExpenseCategory.rent => hindi ? 'किराया' : 'Rent',
    ExpenseCategory.milk => hindi ? 'दूध' : 'Milk',
    ExpenseCategory.water => hindi ? 'पानी' : 'Water',
    ExpenseCategory.other => hindi ? 'अन्य' : 'Other',
  };

  String owesSentence(String from, String to, String amountStr) =>
      hindi ? '$from ➔ $to को $amountStr देगा' : '$from pays $to $amountStr';

  String splitBadge(int selected, int total) => hindi
      ? (selected == total
            ? 'सभी $total में बंटा'
            : '$selected/$total में बंटा')
      : (selected == total ? 'Split all ($total)' : 'Split $selected/$total');

  // Reports & Settings Tab
  String get settingsTitle => hindi ? 'सेटिंग्स' : 'Settings';
  String get reportsPageTitle => hindi ? 'रिपोर्ट' : 'Reports';
  String get consistencyLabel => hindi ? 'हाजिरी दर' : 'Attendance';
  String get currentStreakLabel => hindi ? 'लगातार काम' : 'Streak';
  String get bestStreakLabel => hindi ? 'सर्वश्रेष्ठ' : 'Best';
  String get heatmapTitle => hindi ? 'हाजिरी हीटमैप' : 'Activity Heatmap';
  String get netSavingsLabel => hindi ? 'बचत (नेट)' : 'Net Saved';
  String get avgPerDayLabel => hindi ? 'औसत / दिन' : 'Avg / Day';
  String get regularHoursLabel => hindi ? 'नियमित घं' : 'Shift Hrs';
  String get monthBreakdownTitle =>
      hindi ? 'महीने का पूरा लेखा' : 'Month Breakdown';
  String get period1M => hindi ? '1 माह' : '1M';
  String get period3M => hindi ? '3 माह' : '3M';
  String get period6M => hindi ? '6 माह' : '6M';
  String get period1Y => hindi ? '1 साल' : '1Y';
  String get chartTitle => hindi ? 'कमाई बनाम खर्च' : 'Cashflow Trend';
  String get chartLegendEarnings => hindi ? 'कमाई' : 'Earnings';
  String get chartLegendExpense => hindi ? 'रूम खर्च' : 'Room Spend';
  String get chartLegendAdvance => hindi ? 'एडवांस' : 'Advance';
  String get exportSectionTitle =>
      hindi ? 'ठेकेदार और WhatsApp रिपोर्ट' : 'Reports & Sharing';
  String get exportContractorPdf =>
      hindi ? 'ठेकेदार के लिए PDF रिपोर्ट' : 'Contractor Attendance PDF';
  String get shareSummaryCard =>
      hindi ? 'हाजिरी WhatsApp इमेज कार्ड' : 'Attendance WhatsApp Card';
  String get salarySettingsTitle =>
      hindi ? 'सैलरी और रेट सेटअप' : 'Salary & Rate Setup';
  String get appPreferencesTitle =>
      hindi ? 'ऐप सेटिंग्स और सुरक्षा' : 'Preferences & Security';
  String get languageLabel => hindi ? 'ऐप की भाषा' : 'App Language';
  String get themeLabel => hindi ? 'थीम (डार्क / लाइट)' : 'Theme';
  String get themeSystem => hindi ? 'सिस्टम' : 'System';
  String get themeDark => hindi ? 'डार्क' : 'Dark';
  String get themeLight => hindi ? 'लाइट' : 'Light';
  String get accentColorLabel => hindi ? 'ऐप रंग' : 'Accent Color';
  String get reminderTitle =>
      hindi ? 'शाम हाजिरी रिमाइंडर' : 'Daily Attendance Reminder';
  String get reminderSub =>
      hindi ? 'बिना इंटरनेट ऑफ़लाइन अलर्ट' : 'Offline evening alert';
  String get reminderNotifTitle =>
      hindi ? 'लेबर बुक • आज की हाजिरी' : 'Lebar Book • Daily Check-in';
  String get reminderNotifBody => hindi
      ? 'आज की हाजिरी, OT और खर्ची दर्ज करना न भूलें।'
      : 'Don\'t forget to mark today\'s attendance, OT & expenses.';
  String get testAlertLabel => hindi ? 'टेस्ट' : 'Test';
  String get appLockLabel =>
      hindi ? 'फिंगरप्रिंट / पिन लॉक' : 'Fingerprint / PIN Lock';
  String get appLockSub => hindi
      ? 'ऐप खोलते समय लॉक सुरक्षा'
      : 'Protect ledger with device lock or PIN';
  String get setPinTitle =>
      hindi ? '4-अंकों का पिन सेट करें' : 'Set 4-Digit Backup PIN';
  String get enterPinTitle =>
      hindi ? 'लेबर बुक अनलॉक करें' : 'Unlock Lebar Book';
  String get wrongPin =>
      hindi ? 'गलत पिन, फिर से प्रयास करें' : 'Incorrect PIN, try again';
  String get unlockBiometric =>
      hindi ? 'फिंगरप्रिंट से खोलें' : 'Unlock with Biometric';
  String get backupTitle =>
      hindi ? 'डेटा और फोटो बैकअप (.zip)' : 'Backup & Restore (.zip)';
  String get exportBackup =>
      hindi ? 'पूरा बैकअप (.zip) सेव/शेयर करें' : 'Export Full Backup (.zip)';
  String get exportBackupSub => hindi
      ? 'सारा डेटा + सभी प्रूफ और बिल की फोटो एक ज़िप फाइल में'
      : 'All attendance, rooms & proof photos in one .zip';
  String get restoreBackup =>
      hindi ? 'बैकअप (.zip) से रिस्टोर करें' : 'Restore from Backup (.zip)';
  String get restoreBackupSub => hindi
      ? 'पुरानी .zip बैकअप फाइल चुनकर डेटा वापस लाएँ'
      : 'Import an exported .zip archive';
  String get restoreSuccess => hindi
      ? 'बैकअप सफलतापूर्वक रिस्टोर हुआ!'
      : 'Backup restored successfully!';
  String get restoreFailed =>
      hindi ? 'बैकअप फाइल पढ़ी नहीं जा सकी' : 'Could not restore backup file';
  String get backupExported =>
      hindi ? 'बैकअप फाइल तैयार है' : 'Backup archive ready';
  String get pdfGenerating =>
      hindi ? 'PDF रिपोर्ट बन रही है...' : 'Generating PDF report...';
  String get brandingFooter =>
      hindi ? 'हिसाब बनाया गया: Lebar Book App से' : 'Made with Lebar Book App';
  String get shareCardFooter => hindi
      ? 'Lebar Book • Google Play पर फ्री डाउनलोड करें'
      : 'Lebar Book • Free on Google Play';

  String versionFooter(String versionName) => hindi
      ? 'Lebar Book v$versionName • 100% ऑफ़लाइन व सुरक्षित'
      : 'Lebar Book v$versionName • 100% Offline & Private';
  String get checkForUpdates =>
      hindi ? 'नया अपडेट जांचें' : 'Check for App Updates';
  String checkForUpdatesSub(String currentVersion) => hindi
      ? 'मौजूदा वर्ज़न: v$currentVersion • Play Store से जांचें'
      : 'Current version: v$currentVersion • Google Play Updates';
  String get checkingUpdates =>
      hindi ? 'अपडेट जांचा जा रहा है...' : 'Checking for updates...';
  String get upToDateMsg => hindi
      ? 'आपका ऐप पहले से लेटेस्ट Play Store वर्ज़न पर है!'
      : 'You are already on the latest Play Store version!';
  String get updateCheckFailedMsg => hindi
      ? 'Play Store अपडेट जांच नहीं हो सकी — इंटरनेट व Google Play जांचें।'
      : 'Could not check Play Store updates — verify internet and Google Play.';
  String get updateAvailableTitle =>
      hindi ? 'नया अपडेट ज़रूरी है!' : 'Update Required!';
  String get updateReadyTitle =>
      hindi ? 'अपडेट इंस्टॉल करने को तैयार!' : 'Update Ready to Install!';
  String get mandatoryUpdateDesc => hindi
      ? 'नए सुधार व सुरक्षा के लिए ऐप को आगे चलाने से पहले Google Play Store से अपडेट करना ज़रूरी है।'
      : 'Please install the latest update from Google Play Store to continue using Lebar Book.';
  String get flexibleUpdateReadyDesc => hindi
      ? 'नया अपडेट डाउनलोड हो चुका है। बदलाव लागू करने के लिए रीस्टार्ट दबाएँ।'
      : 'The latest update has finished downloading. Tap below to restart and finish installing.';
  String get restartAndInstall =>
      hindi ? 'रीस्टार्ट व इंस्टॉल करें' : 'Restart & Install';
  String get updateNow => hindi ? 'अभी अपडेट करें' : 'Update Now';
  String get openPlayStoreLabel =>
      hindi ? 'Play Store खोलें' : 'Open Play Store';
  String get playSourceLabel => hindi ? 'Google Play Store' : 'Google Play Store';
  String get apkSourceLabel => hindi ? 'डायरेक्ट APK इंस्टॉल' : 'Direct APK Install';
  String get updateNotOwnedDesc => hindi
      ? 'यह बिल्ड Google Play Store से डाउनलोड नहीं हुआ है — Play ऑटो-अपडेट सिर्फ Play Store वर्ज़न पर काम करता है।'
      : 'This build was not installed from Google Play Store — Play auto-updates only run on Play Store installs.';
  String get updatePlayMissingDesc => hindi
      ? 'इस फोन में Google Play Store उपलब्ध नहीं मिला। नीचे से लिंक खोलें या बाद में प्रयास करें।'
      : 'Google Play Store could not be reached on this device. Open Play Store link below or retry.';
  String get retryCheckLabel => hindi ? 'दोबारा जांचें' : 'Retry';

  // Home Screen Widgets & App Icon Quick Actions
  String get widgetsSectionTitle => hindi
      ? 'होम स्क्रीन विजेट व क्विक टूल्स'
      : 'Home Widgets & Quick Actions';
  String get pinAttWidgetTitle =>
      hindi ? 'हाजिरी व सैलरी विजेट जोड़ें' : 'Add Attendance & Salary Widget';
  String get pinAttWidgetSub => hindi
      ? 'होम स्क्रीन से 1-टैप P, HD, +1h OT और सैलरी देखें'
      : 'Mark P, HD & +1h OT right from your home screen';
  String get pinRoomWidgetTitle =>
      hindi ? 'रूम खर्च व हिसाब विजेट जोड़ें' : 'Add Room Expense Widget';
  String get pinRoomWidgetSub => hindi
      ? 'रूम का कुल खर्च व सेटलमेंट 1-टैप में देखें व जोड़ें'
      : 'See room spend & add expenses directly from home screen';
  String get quickShortcutsInfoTitle => hindi
      ? 'ऐप आइकन क्विक शॉर्टकट सक्रिय'
      : 'App Icon Quick Shortcuts Active';
  String get quickShortcutsInfoSub => hindi
      ? 'फोन की होम स्क्रीन पर ऐप आइकन को दबाकर रखें (Long Press) -> हाजिरी, खर्ची, रूम खर्चा व Widgets पाएं'
      : 'Long-press app icon on home screen for instant Attendance, Advance, Room Expense & Widgets';
  String get pinWidgetSentMsg => hindi
      ? 'विजेट जोड़ने का पॉपअप भेजा गया — Add / जोड़ें दबाएँ!'
      : 'Widget pin prompt sent — tap Add on your home screen!';
  String get pinWidgetFallbackMsg => hindi
      ? 'होम स्क्रीन पर Lebar Book आइकन को दबाकर रखें और Widgets चुनें।'
      : 'Long-press the Lebar Book icon on your home screen and tap Widgets.';

  // Room Book QR Share, Scan & Wi-Fi/Hotspot 2-Way Sync
  String get scanRoomQr => hindi ? 'QR स्कैन कर रूम जोड़ें' : 'Scan Room QR';
  String get scanQrShort => hindi ? 'QR स्कैन' : 'Scan QR';
  String get qrShareAndSync =>
      hindi ? 'QR शेयर व लाइव सिंक' : 'Room QR & Live Sync';
  String get offlineQrTab => hindi ? 'ऑफ़लाइन QR' : 'Offline QR';
  String get liveWifiSyncTab =>
      hindi ? 'लाइव सिंक (Wi-Fi/Hotspot)' : 'Live Sync (Wi-Fi)';
  String get sendQrWhatsApp =>
      hindi ? 'WhatsApp पर QR भेजें' : 'Share QR Image';
  String get copySyncCode => hindi ? 'कोड कॉपी करें' : 'Copy Sync Code';
  String get codeCopiedMsg =>
      hindi ? 'रूम सिंक कोड कॉपी हो गया ✓' : 'Room sync code copied ✓';
  String get pickQrFromGallery =>
      hindi ? 'गैलरी से QR फोटो चुनें' : 'Pick QR Photo';
  String get pasteSyncCode => hindi ? 'सिंक कोड पेस्ट करें' : 'Paste Code';
  String get pasteCodeHint => hindi
      ? 'LBROOM1:... या LBSYNC1:... कोड यहाँ पेस्ट करें'
      : 'Paste LBROOM1:... or LBSYNC1:... code';
  String get applySyncCode =>
      hindi ? 'डेटा जोड़ें / सिंक करें' : 'Import & Sync';
  String get offlineQrHint => hindi
      ? 'कोई भी रूममेट कैमरा से इस QR को स्कैन करे — सारा रूम व खर्चा बिना इंटरनेट उनके फोन में खुल जाएगा।'
      : 'Roommates scan this QR to copy & merge all room members & expenses completely offline.';
  String get liveSyncGuide => hindi
      ? 'दोनों फोन एक ही Wi-Fi या Hotspot से जोड़ें। स्कैन करते ही दोनों फोन के नए खर्चे आपस में बराबर हो जाएंगे।'
      : 'Connect phones to the same Wi-Fi or Hotspot. Scanning merges expenses 2-way across both phones.';
  String get noWifiHotspotDetected => hindi
      ? 'कोई सक्रिय Wi-Fi या Hotspot नेटवर्क नहीं मिला।'
      : 'No active Wi-Fi or Hotspot network found.';
  String get wifiHotspotSteps => hindi
      ? '1. अपने फोन का Hotspot या Wi-Fi चालू करें\n2. रूममेट को उसी नेटवर्क से जोड़ें\n3. नीचे "दोबारा जांचें" दबाएँ'
      : '1. Turn on Mobile Hotspot or Wi-Fi\n2. Connect roommates to the same network\n3. Tap Retry below';
  String get retryLabel => hindi ? 'दोबारा जांचें' : 'Retry';
  String get syncServerActive =>
      hindi ? 'लाइव सिंक चालू है' : 'Live Sync Active';
  String get syncingRoomData => hindi
      ? 'रूममेट के फोन से डेटा सिंक हो रहा है...'
      : 'Syncing room data with roommate...';
  String get invalidRoomQrMsg => hindi
      ? 'यह मान्य Lebar Book रूम QR नहीं है'
      : 'Not a valid Lebar Book room QR';
  String get liveSyncConnectFailed => hindi
      ? 'रूममेट के फोन से कनेक्ट नहीं हो सका — एक ही Wi-Fi / Hotspot जांचें।'
      : 'Could not connect — check both phones share Wi-Fi or Hotspot.';
  String get syncNowButton => hindi ? 'सिंक' : 'Sync';
  String get cameraScanHint => hindi
      ? 'रूममेट के फोन पर दिख रहे QR कोड पर कैमरा रखें'
      : 'Point camera at a roommate’s Room QR code';
  String get galleryNoQrFound => hindi
      ? 'चुनी गई फोटो में कोई QR कोड नहीं मिला'
      : 'No QR code found in selected image';

  String qrTruncatedNote(int shown, int total) => hindi
      ? 'QR सीमा के कारण ताज़ा $shown/$total खर्चे शामिल हैं। पूरे डेटा के लिए लाइव सिंक या कोड कॉपी करें।'
      : 'Showing latest $shown of $total expenses in QR. Use Live Sync or Copy Code for full history.';

  String roomMergedSuccess({
    required String roomName,
    required int addedExpenses,
    required int updatedExpenses,
    required int addedMembers,
    required int totalExpenses,
  }) {
    if (hindi) {
      if (addedExpenses > 0 || updatedExpenses > 0) {
        return '"$roomName" सिंक हुआ: +$addedExpenses नए खर्चे, कुल $totalExpenses खर्चे ✓';
      }
      if (addedMembers > 0) {
        return '"$roomName" सिंक हुआ: +$addedMembers नए सदस्य, कुल $totalExpenses खर्चे ✓';
      }
      return '"$roomName" पहले से अप-टू-डेट है ($totalExpenses खर्चे) ✓';
    }
    if (addedExpenses > 0 || updatedExpenses > 0) {
      return '"$roomName" synced: +$addedExpenses new, $totalExpenses total expenses ✓';
    }
    if (addedMembers > 0) {
      return '"$roomName" synced: +$addedMembers new members, $totalExpenses expenses ✓';
    }
    return '"$roomName" already up to date ($totalExpenses expenses) ✓';
  }

  // Daily Tools Hub: Udhaar Khata, Checklist & Personal Budget
  String get toolsTitle => hindi ? 'टूल्स व बजट' : 'Tools & Budget';
  String get toolsSubtitle => hindi
      ? 'उधार · चेकलिस्ट · पर्सनल बजट'
      : 'Udhaar · Checklist · Budget';
  String get udhaarTabLabel => hindi ? 'उधार' : 'Udhaar';
  String get checklistTabLabel => hindi ? 'चेकलिस्ट' : 'Checklist';
  String get budgetTabLabel => hindi ? 'बजट' : 'Budget';

  // Checklist
  String get checklistTitle =>
      hindi ? 'खरीददारी चेकलिस्ट' : 'Shopping Checklist';
  String get checklistEmpty => hindi
      ? 'अभी लिस्ट खाली है — ऊपर सामान लिखें या त्वरित टैग दबाएँ।'
      : 'Checklist is empty — add items above or tap quick picks.';
  String get itemTitleHint =>
      hindi ? 'सामान (जैसे: आटा, सीमेंट)' : 'Item (e.g. Atta, Cement)';
  String get qtyHint => hindi ? 'मात्रा (2kg)' : 'Qty (2kg)';
  String get estCostHint => hindi ? '₹ अनुमान' : '₹ Est.';
  String get quickPicksLabel =>
      hindi ? 'झटपट जोड़ें (1-टैप):' : 'Quick Add Picks:';
  String get boughtLabel => hindi ? 'खरीदा' : 'Bought';
  String get estimatedLabel => hindi ? 'अनुमान' : 'Est.';
  String get clearDoneLabel => hindi ? 'खरीदा साफ़' : 'Clear Done';
  String get sendToRoomBookLabel =>
      hindi ? 'रूम खर्चा में जोड़ें' : 'Add to Room Book';
  String get sentToRoomSuccess => hindi
      ? 'खरीदे गए सामान रूम बुक खर्चे में जुड़े ✓'
      : 'Added bought items to Room Book ✓';
  String get shareChecklistLabel => hindi ? 'शेयर करें' : 'Share';
  String get pendingOnlyLabel => hindi ? 'सिर्फ बाकी' : 'Pending';
  String get allItemsLabel => hindi ? 'सभी' : 'All';
  String get shareCardImageLabel => hindi ? 'पर्ची कार्ड' : 'Card';
  String get shareTextLabel => hindi ? 'टेक्स्ट' : 'Text';
  String get copyListLabel => hindi ? 'कॉपी' : 'Copy';

  // Personal Budget Planner (concise icon-driven labels)
  String get budgetSafeTag => hindi ? 'बजट में' : 'On Track';
  String get budgetWarnTag => hindi ? 'ध्यान दें' : 'Near Cap';
  String get budgetOverTag => hindi ? 'लिमिट पार' : 'Over Cap';
  String get budgetRemainingLabel => hindi ? 'बचा बजट' : 'Remaining';
  String get budgetSpentLabel => hindi ? 'कुल खर्च' : 'Spent';
  String get budgetIncomeLabel => hindi ? 'कुल कमाई' : 'Income';
  String get budgetDailySafeLabel => hindi ? 'दैनिक सीमा' : 'Daily Safe';
  String get budgetCashSavedLabel => hindi ? 'नेट बचत' : 'Saved';
  String get budgetAddExpenseBtn => hindi ? '+ खर्च' : '+ Expense';
  String get budgetAddIncomeBtn => hindi ? '+ आय' : '+ Income';
  String get budgetSetupTitle => hindi ? 'बजट सेटअप' : 'Budget Setup';
  String get budgetLimitLabel => hindi ? 'मासिक खर्च लिमिट (₹)' : 'Monthly Cap (₹)';
  String get budgetSavingsTargetLabel => hindi ? 'बचत लक्ष्य (₹)' : 'Savings Goal (₹)';
  String get budgetSyncSalaryLabel => hindi ? 'Lebar कमाई ऑटो-जोड़ें' : 'Auto-sync Work Pay';
  String get budgetSyncRoomLabel => hindi ? 'Room हिस्सा ऑटो-जोड़ें' : 'Auto-sync Room Share';
  String get budgetWhoAmILabel => hindi ? 'रूम में मेरा नाम' : 'My Room Profile';
  String get budgetCategoryCapLabel => hindi ? 'कैटेगरी लिमिट (₹)' : 'Category Caps (₹)';
  String get budgetBreakdownTitle => hindi ? 'खर्च ब्रेकडाउन' : 'Spend Breakdown';
  String get budgetFixedBillsTitle => hindi ? 'तय बिल / EMI' : 'Fixed Bills';
  String get budgetAddBillBtn => hindi ? '+ बिल' : '+ Bill';
  String get budgetPaidTag => hindi ? 'पेड ✓' : 'Paid ✓';
  String get budgetDueTag => hindi ? 'बाकी' : 'Due';
  String get budgetGoalsTitle => hindi ? 'बचत गोल (गुल्लक)' : 'Savings Goals';
  String get budgetAddGoalBtn => hindi ? '+ गोल' : '+ Goal';
  String get budgetRecentTxTitle => hindi ? 'लेन-देन लॉग' : 'Transactions';
  String get budgetAutoTag => hindi ? 'ऑटो' : 'Auto';
  String get budgetTxTitleHint => hindi ? 'विवरण (जैसे: सब्ज़ी, रिचार्ज)' : 'Note (e.g. Ration)';
  String get budgetGoalTitleHint => hindi ? 'लक्ष्य (जैसे: बाइक, इमरजेंसी)' : 'Goal (e.g. Bike, Fund)';
  String get budgetBillTitleHint => hindi ? 'बिल (जैसे: किराया, रिचार्ज)' : 'Bill (e.g. Rent, WiFi)';
  String get budgetTargetLabel => hindi ? 'लक्ष्य (₹)' : 'Target (₹)';
  String get budgetSavedSoFarLabel => hindi ? 'जमा (₹)' : 'Saved (₹)';
  String get budgetDueDayLabel => hindi ? 'तारीख' : 'Day';
  String get budgetFilterExp => hindi ? 'खर्च' : 'Expense';
  String get budgetFilterInc => hindi ? 'आय' : 'Income';
  String get budgetEmptyTx => hindi ? 'कोई एंट्री नहीं — "+ खर्च / + आय" दबाएँ' : 'No entries yet';
  String get budgetEmptyBills => hindi ? 'किराया या रिचार्ज जैसा बिल जोड़ें' : 'Add rent or recurring bills';
  String get budgetEmptyGoals => hindi ? 'नया बचत लक्ष्य जोड़ें' : 'Create a savings goal';
  String get budgetCardTitle => hindi ? 'पर्सनल बजट' : 'Personal Budget';

  String budgetCatLabel(BudgetCategory cat) => switch (cat) {
    BudgetCategory.foodRation => hindi ? 'राशन/खाना' : 'Food',
    BudgetCategory.rentRoom => hindi ? 'कमरा/किराया' : 'Room',
    BudgetCategory.transport => hindi ? 'यात्रा' : 'Travel',
    BudgetCategory.billsRecharge => hindi ? 'बिल/रिचार्ज' : 'Bills',
    BudgetCategory.health => hindi ? 'दवाई/सेहत' : 'Health',
    BudgetCategory.familyHome => hindi ? 'परिवार/गांव' : 'Family',
    BudgetCategory.shopping => hindi ? 'खरीदारी' : 'Shop',
    BudgetCategory.savings => hindi ? 'बचत' : 'Savings',
    BudgetCategory.salary => hindi ? 'वेतन' : 'Salary',
    BudgetCategory.extraIncome => hindi ? 'अन्य आय' : 'Bonus',
    BudgetCategory.other => hindi ? 'अन्य' : 'Other',
  };

  List<String> get checklistQuickPicks => hindi
      ? const [
          'आटा',
          'चावल',
          'दाल',
          'सरसों तेल',
          'गैस',
          'सब्ज़ी',
          'दूध',
          'चाय-चीनी',
          'सीमेंट',
          'कील/तार',
        ]
      : const [
          'Atta',
          'Rice',
          'Dal',
          'Oil',
          'Gas',
          'Vegetables',
          'Milk',
          'Tea/Sugar',
          'Cement',
          'Nails',
        ];

  String checklistCatLabel(ChecklistCategory cat) => switch (cat) {
    ChecklistCategory.ration => hindi ? 'राशन' : 'Ration',
    ChecklistCategory.vegetables => hindi ? 'सब्ज़ी' : 'Veg',
    ChecklistCategory.siteTools => hindi ? 'साइट सामान' : 'Site',
    ChecklistCategory.other => hindi ? 'अन्य' : 'Other',
  };

  // Udhaar Khata
  String get udhaarTotalToGet => hindi ? 'लेना है (+)' : 'To Receive (+)';
  String get udhaarTotalToGive => hindi ? 'देना है (−)' : 'To Give (−)';
  String get udhaarGivenBtn => hindi ? '+ उधार दिया' : '+ Gave Udhaar';
  String get udhaarReceivedBtn => hindi ? '+ जमा / मिला' : '+ Got Money';
  String get udhaarGivenTag => hindi ? 'दिया' : 'Gave';
  String get udhaarReceivedTag => hindi ? 'मिला' : 'Got';
  String get udhaarWillGet => hindi ? 'लेना है' : 'Will Get';
  String get udhaarWillGive => hindi ? 'देना है' : 'Will Give';
  String get udhaarSettled => hindi ? 'बराबर ✓' : 'Settled ✓';
  String get udhaarEmptyTitle =>
      hindi ? 'अभी कोई उधार खाता दर्ज नहीं है' : 'No Udhaar ledger entries yet';
  String get udhaarEmptySub => hindi
      ? 'किसी लेबर, दोस्त या दुकानदार को उधार दिया या लिया हो तो ऊपर "+ उधार दिया / मिला" से लिखें।'
      : 'Record money lent or borrowed with workers, roommates or shops using the buttons above.';
  String get personNameLabel =>
      hindi ? 'व्यक्ति / लेबर का नाम' : 'Person / Worker Name';
  String get personNameHint =>
      hindi ? 'जैसे: रमेश कुमार, किराना दुकान' : 'e.g. Ramesh Kumar';
  String get quickPeopleLabel =>
      hindi ? 'टीम / रूम / पुराने नाम:' : 'Quick Contacts:';
  String get udhaarAmountLabel => hindi ? 'रकम (₹)' : 'Amount (₹)';
  String get udhaarNoteHint =>
      hindi ? 'नोट (जैसे: दवाई, नाश्ता, एडवांस)' : 'Note (e.g. food, advance)';
  String get udhaarSearchHint => hindi ? 'नाम खोजें...' : 'Search name...';
  String get filterToGet => hindi ? 'लेना है' : 'To Get';
  String get filterToGive => hindi ? 'देना है' : 'To Give';
  String get filterSettled => hindi ? 'बराबर' : 'Settled';
  String get settleFullBtn => hindi ? 'चुकता (हिसाब बराबर)' : 'Settle Full';
  String get settleConfirmMsg => hindi
      ? 'क्या बचा हुआ पूरा बैलेंस चुकता दर्ज करके हिसाब 0 कर दें?'
      : 'Record full clearing payment to settle this ledger to ₹0?';
  String get totalGivenLabel => hindi ? 'कुल दिया' : 'Total Given';
  String get totalReceivedLabel => hindi ? 'कुल मिला' : 'Total Got';
  String get entrySavedMsg => hindi ? 'एंट्री सेव हो गई ✓' : 'Entry saved ✓';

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
      hindi ? 'सहायता और कानूनी जानकारी' : 'Support & Legal';
  String get rateAppTitle =>
      hindi ? 'Play Store पर रेटिंग दें' : 'Rate on Play Store';
  String get rateAppSub => hindi
      ? 'ऐप पसंद आया? रिव्यू देकर मदद करें'
      : 'Enjoying Lebar Book? Leave a quick rating';
  String get shareAppTitle =>
      hindi ? 'मित्रों को ऐप शेयर करें' : 'Share App with Friends';
  String get shareAppSub => hindi
      ? 'रूममेट, वर्कर और ठेकेदार को Play Store लिंक भेजें'
      : 'Invite roommates, coworkers & contractors';
  String get shareAppSheetDesc => hindi
      ? 'QR स्कैन करवाएँ या सीधे WhatsApp से Play Store लिंक भेजें'
      : 'Scan QR or send the Google Play link via WhatsApp';
  String get scanQrToDownloadHint => hindi
      ? 'पास बैठे मित्र के फोन से QR स्कैन कर Play Store खोलें'
      : 'Scan with a friend\'s camera to open Google Play';
  String get shareAudienceWorker =>
      hindi ? 'सभी वर्कर' : 'For Workers';
  String get shareAudienceRoommate =>
      hindi ? 'रूममेट्स' : 'Roommates';
  String get shareAudienceContractor =>
      hindi ? 'ठेकेदार' : 'Contractors';
  String get shareNowBtn =>
      hindi ? 'WhatsApp / शेयर करें' : 'Share on WhatsApp';
  String get copyLinkBtn =>
      hindi ? 'लिंक कॉपी करें' : 'Copy Link';
  String get reviewPopupTitle =>
      hindi ? 'लेबर बुक कैसा लग रहा है?' : 'Enjoying Lebar Book?';
  String get reviewPopupDesc => hindi
      ? 'Play Store पर आपकी 1 रेटिंग से हम ऐप को हमेशा मुफ़्त और बेहतर बनाए रख पाते हैं।'
      : 'Your quick rating on Google Play keeps Lebar Book free and improving.';
  String get reviewRateNowBtn =>
      hindi ? 'Google Play पर रेटिंग दें' : 'Rate on Google Play';
  String get reviewFeedbackBtn => hindi ? 'सुझाव भेजें' : 'Send Feedback';
  String get reviewLaterBtn => hindi ? 'बाद में' : 'Later';
  String get emailSupportTitle =>
      hindi ? 'सपोर्ट ईमेल (Support)' : 'Support Email';
  String get websiteSupportTitle =>
      hindi ? 'सहायता और वेबसाइट (FAQ)' : 'Help & Website';
  String get websiteSupportSub => 'lebarbook.procsctools.in/support.html';
  String get privacyPolicyTitle =>
      hindi ? 'प्राइवेसी पॉलिसी' : 'Privacy Policy';
  String get privacyPolicySub => 'lebarbook.procsctools.in/privacy.html';
  String get termsTitle => hindi ? 'नियम और शर्तें' : 'Terms of Use';
  String get termsSub => 'lebarbook.procsctools.in/terms.html';
  String linkCopiedMsg(String text) =>
      hindi ? 'कॉपी किया गया: $text' : 'Copied: $text';

  // Salary Payments & Carry-forward Ledger (पगार मिली / बाकी हिसाब)
  String get salaryLedgerTitle => hindi ? 'पगार का हिसाब' : 'Salary Account';
  String get ledgerOpeningLabel => hindi ? 'पिछला बाकी' : 'Previous Pending';
  String get ledgerOpeningExtraLabel =>
      hindi ? 'पिछला ज़्यादा मिला' : 'Previous Extra Paid';
  String get ledgerMonthNetLabel =>
      hindi ? 'इस महीने की कमाई (खर्ची घटाकर)' : 'This Month (after advance)';
  String ledgerPaidLabel(bool contractor) => contractor
      ? (hindi ? 'पगार दी' : 'Salary Paid')
      : (hindi ? 'पगार मिली' : 'Salary Received');
  String get ledgerClosingLabel => hindi ? 'अभी बाकी' : 'Still Pending';
  String get ledgerClosingExtraLabel =>
      hindi ? 'ज़्यादा मिला (एडवांस)' : 'Paid Extra (Advance)';
  String get ledgerSettledLabel => hindi ? 'पूरा चुकता ✓' : 'Fully Settled ✓';
  String addPaymentBtn(bool contractor) => contractor
      ? (hindi ? '+ पगार दी' : '+ Paid Salary')
      : (hindi ? '+ पगार मिली' : '+ Got Salary');
  String get ledgerSettleFullBtn => hindi ? 'पूरा बाकी चुकता' : 'Settle Full';
  String get paymentForMonthLabel =>
      hindi ? 'किस महीने की पगार' : 'Salary for Month';
  String get paymentDateLabel => hindi ? 'पैसा मिलने की तारीख' : 'Paid On';
  String get paymentAmountLabel => hindi ? 'रकम (₹)' : 'Amount (₹)';
  String get paymentNoteHint =>
      hindi ? 'जैसे: नकद, UPI, बैंक' : 'e.g. Cash, UPI, Bank';
  String get paymentAmountError =>
      hindi ? 'सही रकम लिखें' : 'Enter a valid amount';
  String get paymentSavedMsg => hindi ? 'पगार दर्ज हो गई' : 'Salary recorded';
  String get paymentDeletedMsg => hindi ? 'एंट्री हटा दी' : 'Entry deleted';
  String get deletePaymentConfirm =>
      hindi ? 'यह पगार एंट्री हटानी है?' : 'Delete this salary entry?';
  String get ledgerStartHint => hindi
      ? 'जिस महीने आप पहली बार पगार दर्ज करेंगे, उसी से आगे का बाकी अपने आप जुड़ता जाएगा।'
      : 'Pending balance carries forward from the first month you record a salary payment.';

  // Backup Reminder
  String lastBackupInfo(int days) => switch (days) {
    < 0 => hindi ? 'अभी तक कोई बैकअप नहीं लिया' : 'No backup taken yet',
    0 => hindi ? 'आखिरी बैकअप: आज' : 'Last backup: today',
    1 => hindi ? 'आखिरी बैकअप: कल' : 'Last backup: yesterday',
    _ => hindi ? 'आखिरी बैकअप: $days दिन पहले' : 'Last backup: $days days ago',
  };
  String get backupReminderTitle =>
      hindi ? 'अपना हिसाब सुरक्षित करें' : 'Keep your records safe';
  String backupReminderBody(int days) => days < 0
      ? (hindi
            ? 'फोन खोया या खराब हुआ तो सारी हाजिरी और फोटो चली जाएगी। बैकअप फाइल WhatsApp (खुद को) या Google Drive पर भेज दें।'
            : 'If your phone is lost, all attendance & photos are gone. Send a backup to yourself on WhatsApp or Google Drive.')
      : (hindi
            ? '$days दिन से बैकअप नहीं लिया। नया बैकअप WhatsApp (खुद को) या Google Drive पर भेज दें।'
            : 'No backup for $days days. Send a fresh backup to WhatsApp (yourself) or Google Drive.');
  String get backupNowBtn => hindi ? 'अभी बैकअप लें' : 'Backup Now';
  String get backupLaterBtn => hindi ? '3 दिन बाद' : 'In 3 days';

  // Backup Password
  String get backupPasswordTitle =>
      hindi ? 'बैकअप पर पासवर्ड' : 'Backup Password';
  String get backupPasswordOnSub => hindi
      ? 'चालू: बैकअप फाइल बिना पासवर्ड के नहीं खुलेगी'
      : 'On: backup file needs this password to open';
  String get backupPasswordOffSub => hindi
      ? 'बंद: कोई भी बैकअप फाइल खोलकर हिसाब और फोटो देख सकता है'
      : 'Off: anyone with the file can see your records & photos';
  String get backupPasswordWarn => hindi
      ? 'यह पासवर्ड कहीं लिखकर रखें। पासवर्ड भूल गए तो बैकअप फाइल कभी नहीं खुलेगी।'
      : 'Write this password down. If you forget it, the backup can never be opened.';
  String get backupPasswordLabel => hindi ? 'पासवर्ड' : 'Password';
  String get backupPasswordAskTitle =>
      hindi ? 'बैकअप का पासवर्ड डालें' : 'Enter Backup Password';
  String get backupPasswordAskBody => hindi
      ? 'यह बैकअप फाइल पासवर्ड से लॉक है।'
      : 'This backup file is password protected.';
  String get backupPasswordWrong =>
      hindi ? 'पासवर्ड गलत है, फिर से कोशिश करें' : 'Wrong password, try again';
  String get backupPasswordEmpty =>
      hindi ? 'पासवर्ड लिखें' : 'Enter the password';
  String get backupPasswordTooShort =>
      hindi ? 'कम से कम 4 अक्षर/अंक रखें' : 'Use at least 4 characters';
  String get backupPasswordRemoveBtn =>
      hindi ? 'पासवर्ड हटाएँ' : 'Remove';
  String get backupPasswordSavedMsg => hindi
      ? 'अब हर बैकअप पासवर्ड से लॉक होगा'
      : 'Backups will now be password protected';
  String get backupPasswordRemovedMsg =>
      hindi ? 'बैकअप पासवर्ड हटा दिया' : 'Backup password removed';

  // Voice Entry (बोलकर हाजिरी)
  String get voiceTooltip => hindi ? 'बोलकर एंट्री करें' : 'Voice entry';
  String get voicePrompt => hindi
      ? 'बोलें: "आज हाजिर, 2 घंटे ओवरटाइम, 500 खर्ची"'
      : 'Say: "Present, 2 hours overtime, 500 advance"';
  String get voiceConfirmTitle =>
      hindi ? 'आज की एंट्री सही है?' : "Save today's entry?";
  String voiceNotUnderstood(String heard) => hindi
      ? 'समझ नहीं आया: "$heard"। "हाजिर", "2 घंटे ओवरटाइम" या "500 खर्ची" जैसा बोलें।'
      : 'Could not understand: "$heard". Try "present", "2 hours overtime" or "500 advance".';
  String get voiceUnavailable => hindi
      ? 'इस फोन में बोलकर लिखने की सुविधा (Google) नहीं मिली'
      : 'Speech recognition (Google) is not available on this phone';

  // Attendance Match (ठेकेदार ↔ मज़दूर हाजिरी मिलान)
  String get matchTitle => hindi ? 'हाजिरी मिलान (QR)' : 'Match Attendance (QR)';
  String get matchSubtitle => hindi
      ? 'ठेकेदार और मज़दूर अपनी-अपनी हाजिरी मिलाएँ, ताकि महीने के अंत में झगड़ा न हो।'
      : 'Contractor & worker compare records to avoid month-end disputes.';
  String get matchBtn => hindi ? 'मिलान' : 'Match';
  String get matchShowMine => hindi ? 'मेरा QR' : 'My QR';
  String get matchScanOther => hindi ? 'स्कैन करके मिलाएँ' : 'Scan & Compare';
  String get matchDaysWord => hindi ? 'दिन' : 'days';
  String get matchShowHint => hindi
      ? 'सामने वाला अपने Lebar Book में "स्कैन करके मिलाएँ" से इसे स्कैन करे।'
      : 'The other person scans this from "Scan & Compare" in their Lebar Book.';
  String get matchShareCodeBtn =>
      hindi ? 'कोड WhatsApp पर भेजें' : 'Send code on WhatsApp';
  String matchShareText(String name, String month) => hindi
      ? 'Lebar Book हाजिरी: $name • $month\nLebar Book में "हाजिरी मिलान" → "स्कैन करके मिलाएँ" → "कोड पेस्ट करें" में यह कोड डालें:'
      : 'Lebar Book attendance: $name • $month\nIn Lebar Book open "Match Attendance" → "Scan & Compare" → paste this code:';
  String matchScanHint(String ledger) => hindi
      ? 'आपका "$ledger" वाला हिसाब मिलाया जाएगा। दूसरा मज़दूर चुनना हो तो पहले उसे ऊपर से चुनें।'
      : 'Your "$ledger" ledger will be compared. Switch worker first if needed.';
  String get matchCompareBtn => hindi ? 'मिलाएँ' : 'Compare';
  String get matchInvalidCode => hindi
      ? 'यह Lebar Book का हाजिरी QR/कोड नहीं है'
      : 'Not a Lebar Book attendance QR/code';
  String matchAllGood(int days) => hindi
      ? 'सब मेल खाता है ✓ ($days दिन)'
      : 'Everything matches ✓ ($days days)';
  String matchSomeDiff(int diff, int same) => hindi
      ? '$diff दिन में फ़र्क है, $same दिन मेल खाते हैं'
      : '$diff days differ, $same days match';
  String get matchMineLabel => hindi ? 'मेरा' : 'Mine';
  String get matchTheirsLabel => hindi ? 'उनका' : 'Theirs';
  String get matchNotMarked => hindi ? 'दर्ज नहीं' : 'Not marked';
  String get matchScanAgain => hindi ? 'फिर से स्कैन करें' : 'Scan again';
}
