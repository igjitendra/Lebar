import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';

class AppStrings {
  const AppStrings({required this.hindi});

  final bool hindi;

  factory AppStrings.fromCode(String code) =>
      AppStrings(hindi: code.toLowerCase().startsWith('hi'));

  String get appTitle => hindi ? 'लेबर बुक' : 'Lebar Book';
  String get appTagline => hindi
      ? 'हाजिरी, ओवरटाइम और रूम खर्च का आसान हिसाब'
      : 'Hajiri, Overtime & Room Hisab';

  // Tabs
  String get tabLebarBook => hindi ? 'लेबर बुक' : 'Lebar Book';
  String get tabRoomBook => hindi ? 'रूम बुक' : 'Room Book';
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
      ? 'फैक्ट्री, कंस्ट्रक्शन साइट और रूममेट्स के खर्चों का पक्का हिसाब — बिना इंटरनेट के।'
      : 'Track site attendance, overtime, photo proofs & room expenses 100% offline.';
  String get onbFreeTitle =>
      hindi ? '100% फ्री, कोई सब्सक्रिप्शन नहीं' : '100% Free, No Subscription';
  String get onbFreeBody => hindi
      ? 'सभी फीचर्स बिना किसी मंथली चार्ज या विज्ञापन के।'
      : 'Every feature unlocked with zero ads or monthly fees.';
  String get onbOfflineTitle =>
      hindi ? '100% ऑफ़लाइन और प्राइवेट' : '100% Offline & Private';
  String get onbOfflineBody => hindi
      ? 'बिना नेटवर्क वाली साइट पर भी चले, डेटा सिर्फ आपके फोन में।'
      : 'Works at zero-network sites. All records stay on your phone.';
  String get onbBackupTitle =>
      hindi ? 'आसान बैकअप और PDF शेयर' : 'Easy Backup & PDF Share';
  String get onbBackupBody => hindi
      ? 'ठेकेदार को WhatsApp पर प्रूफ के साथ पक्की रिपोर्ट भेजें।'
      : 'Share timestamped proof PDFs with contractors on WhatsApp.';

  String onbStepLabel(int step, int total) =>
      hindi ? 'स्टेप $step / $total' : 'STEP $step OF $total';

  String get onbStep1Title => hindi
      ? 'हाजिरी, OT और पक्का फोटो प्रूफ'
      : '1-Tap Attendance & Photo Proof';
  String get onbStep1Body => hindi
      ? 'बस 1 टैप में P, HD या A लगाएँ। फोटो खींचते ही तारीख और समय अपने आप छप जाएगा — महीने के अंत में कोई बहस नहीं।'
      : 'Mark P, HD or A in one tap. Camera proofs stamp date & time automatically so there are zero disputes at payday.';

  String get onbStep2Title => hindi
      ? 'रूम का राशन और किराया, बराबर हिसाब'
      : 'Smart Room Expense Auto-Split';
  String get onbStep2Body => hindi
      ? 'कौन गांव गया, किसने सब्ज़ी ली — सब ऑटोमैटिक बंटेगा। अंत में साफ दिखेगा किसको कितना देना है।'
      : 'Exclude roommates who went home and split ration, rent & bills fairly. See exact transfers in one tap.';

  String get onbStep3Title =>
      hindi ? 'अपनी दिहाड़ी या सैलरी सेट करें' : 'Set Your Wage & OT Rate';
  String get onbStep3Body => hindi
      ? 'बाद में आप इसे कभी भी रिपोर्ट टैब से बदल सकते हैं।'
      : 'You can update your rate anytime later in Reports & Settings.';

  String get chooseLanguage => hindi ? 'भाषा चुनें' : 'Choose Language';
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
  String get dailyWage => hindi ? 'दिहाड़ी (Daily Wage)' : 'Daily Wage';
  String get monthlySalary =>
      hindi ? 'मासिक सैलरी (Monthly)' : 'Monthly Salary';
  String get dailyWageShort => hindi ? 'दिहाड़ी' : 'Daily';
  String get monthlySalaryShort => hindi ? 'मासिक' : 'Monthly';
  String get dailyRateLabel =>
      hindi ? 'रोज़ की दिहाड़ी (₹)' : 'Daily Wage Rate (₹)';
  String get monthlyRateLabel =>
      hindi ? 'महीने की सैलरी (₹)' : 'Monthly Salary (₹)';
  String get otRateLabel =>
      hindi ? 'ओवरटाइम रेट (₹ / घंटा)' : 'OT Rate (₹ / Hour)';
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
  String get totalEarned => hindi ? 'कुल कमाई' : 'Total Earned';
  String get daysWorked => hindi ? 'कुल दिन' : 'Days';
  String get overtime => hindi ? 'ओवरटाइम' : 'Overtime';
  String get advance => hindi ? 'एडवांस' : 'Advance';
  String get advanceKharchi =>
      hindi ? 'खर्ची / एडवांस (₹)' : 'Kharchi / Advance (₹)';
  String get present => hindi ? 'हाजिर (P)' : 'Present (P)';
  String get halfDay => hindi ? 'आधा दिन (HD)' : 'Half Day (HD)';
  String get absent => hindi ? 'छुट्टी (A)' : 'Absent (A)';
  String get quickMarkToday =>
      hindi ? 'आज की हाजिरी लगाएँ' : 'Mark Today\'s Attendance';
  String get pendingTodayBadge => hindi ? 'हाजिरी बाकी' : 'Pending';
  String get todayMarked => hindi ? 'आज की हाजिरी दर्ज है' : 'Today is marked';
  String get tapDayHint => hindi
      ? 'किसी भी तारीख पर टैप करके हाजिरी, OT, एडवांस या फोटो प्रूफ जोड़ें'
      : 'Tap any date to mark attendance, OT, advance or photo proof';
  String get statusLabel => hindi ? 'हाजिरी स्टेटस' : 'Attendance Status';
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
      ? 'इस महीने अभी कोई हाजिरी दर्ज नहीं है। ऊपर P / HD / A दबाकर आज से शुरुआत करें।'
      : 'No attendance marked this month yet. Tap Today or any date above.';
  String get clearEntry => hindi ? 'रिकॉर्ड हटाएँ' : 'Clear This Day';
  String get proofCountBadge => hindi ? 'प्रूफ' : 'Proof';

  String statusText(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => present,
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
  String get markPaidTitle =>
      hindi ? 'हिसाब चुकता दर्ज करें?' : 'Record Payment?';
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
  String get inviteCode => hindi ? 'रूम कोड' : 'Room Code';
  String get shareInvite => hindi ? 'कोड भेजें' : 'Share Code';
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
  String get reportsTitle =>
      hindi ? 'रिपोर्ट और सेटिंग्स' : 'Reports & Settings';
  String get chartTitle => hindi
      ? 'पिछले 6 महीनों की कमाई बनाम खर्च'
      : '6-Month Earnings vs Room Expense';
  String get chartLegendEarnings => hindi ? 'कमाई' : 'Earnings';
  String get chartLegendExpense => hindi ? 'रूम खर्च' : 'Room Spend';
  String get chartLegendAdvance => hindi ? 'एडवांस' : 'Advance';
  String get exportSectionTitle =>
      hindi ? 'ठेकेदार और WhatsApp रिपोर्ट' : 'Reports & Sharing';
  String get exportContractorPdf =>
      hindi ? 'ठेकेदार के लिए PDF रिपोर्ट' : 'Contractor Attendance PDF';
  String get exportContractorPdfSub => hindi
      ? 'पूरी हाजिरी, OT, एडवांस और फोटो प्रूफ एक PDF में'
      : 'Full attendance, OT, advance & photo proofs PDF';
  String get shareSummaryCard =>
      hindi ? 'हाजिरी WhatsApp इमेज कार्ड' : 'Attendance WhatsApp Card';
  String get shareSummaryCardSub => hindi
      ? 'WhatsApp पर भेजने के लिए साफ हिंदी समरी कार्ड'
      : 'Clean Hindi/English summary image for WhatsApp';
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
  String get appVersionFooter => hindi
      ? 'Lebar Book v1.0 • 100% ऑफ़लाइन और विज्ञापन-मुक्त'
      : 'Lebar Book v1.0 • 100% Offline & Ad-Free';
}
