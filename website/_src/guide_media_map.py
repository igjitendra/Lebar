"""Mapping of all 54 guides to their cover thumbnail screen and in-article app screenshots."""

# Each entry:
# slug -> {
#   "thumb": screen filename stem (without .webp),
#   "shots": [(screen_stem, caption_en, caption_hi), ...],  # 1 or 2 contextual screenshots per guide
# }

GUIDE_MEDIA: dict[str, dict] = {
    # ---------------- APP ----------------
    "first-time-setup": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Set Daily or Monthly pay, shift hours, OT multiplier, and Paid Sunday once in Salary & Rate Setup.", "सैलरी और रेट सेटअप में एक बार दिहाड़ी/मासिक, शिफ्ट घंटे, OT तरीका और पेड रविवार चुनें।"),
            ("23_settings_security", "Turn on Fingerprint/PIN lock, 8 PM offline reminder, and Hindi/English switch anytime in Settings.", "सेटिंग्स में कभी भी हिंदी/English भाषा, फिंगरप्रिंट लॉक और शाम 8 बजे का रिमाइंडर चालू करें।"),
        ],
    },
    "backup-zip-restore": {
        "thumb": "24_settings_backup",
        "shots": [
            ("24_settings_backup", "Export Full Backup (.zip) or restore anytime completely offline — includes attendance, rooms, udhaar, and proof photos.", "बिना इंटरनेट के पूरा बैकअप (.zip) बनाएँ या पुराने फ़ोन का डेटा वापस लाएँ — सभी फ़ोटो समेत।"),
        ],
    },
    "backup-password": {
        "thumb": "25_password_dialog",
        "shots": [
            ("25_password_dialog", "Lock your .zip backup with a strong AES password before saving it to WhatsApp or Google Drive.", "WhatsApp या Google Drive पर भेजने से पहले अपनी .zip बैकअप फ़ाइल पर पासवर्ड लॉक लगाएँ।"),
            ("24_settings_backup", "Backup Password status is clearly visible in Settings right above Restore from Backup (.zip).", "सेटिंग्स में बैकअप पासवर्ड की स्थिति साफ़ दिखती है; आप इसे कभी भी बदल या हटा सकते हैं।"),
        ],
    },
    "change-phone-move-data": {
        "thumb": "24_settings_backup",
        "shots": [
            ("24_settings_backup", "Create one Full Backup (.zip) on your old phone, send it to your new phone, and tap Restore from Backup.", "पुराने फ़ोन से .zip बैकअप बनाकर नए फ़ोन में भेजें और 'बैकअप (.zip) से रिस्टोर करें' पर टैप करें।"),
        ],
    },
    "app-lock-pin": {
        "thumb": "23_settings_security",
        "shots": [
            ("23_settings_security", "Enable Fingerprint / PIN Lock in Settings so no one else using your phone can open your salary or udhaar ledger.", "सेटिंग्स में फिंगरप्रिंट / पिन लॉक चालू करें ताकि फ़ोन हाथ में आने पर भी कोई आपकी पगार या उधार न देखे।"),
        ],
    },
    "home-screen-widget": {
        "thumb": "23_settings_security",
        "shots": [
            ("23_settings_security", "Pin Home Screen Widgets for 1-tap attendance & OT, plus room expense totals, directly from Settings.", "सेटिंग्स से सीधे होम स्क्रीन पर हाजिरी-सैलरी और रूम खर्च के विजेट 1 टैप में जोड़ें।"),
            ("01_home", "Widgets stay synced with your main Lebar Book attendance and salary balance on the home screen.", "होम स्क्रीन विजेट आपकी मुख्य लेबर बुक हाजिरी और सैलरी हिसाब से हमेशा जुड़े रहते हैं।"),
        ],
    },
    "voice-entry": {
        "thumb": "06_voice",
        "shots": [
            ("06_voice", "Speak naturally in Hindi, Hinglish, or English — verify the parsed Attendance, OT, and Kharchi card, then tap Save.", "हिंदी, हिंग्लिश या अंग्रेज़ी में बोलें — सेव करने से पहले ऐप हाजिरी, OT और खर्ची कार्ड दिखाकर पक्का कराता है।"),
        ],
    },
    "reports-heatmap": {
        "thumb": "21_reports_top",
        "shots": [
            ("21_reports_top", "Track attendance %, streak flame, 12-week consistency heatmap, and 6-month Earnings vs Room Spend charts.", "हाजिरी प्रतिशत, लगातार काम का स्ट्रीक, 12 हफ़्ते का हीटमैप और कमाई बनाम खर्च का ग्राफ़ देखें।"),
        ],
    },
    "daily-reminder": {
        "thumb": "23_settings_security",
        "shots": [
            ("23_settings_security", "Pick any evening time (such as 8:00 PM) and tap Test to verify your offline daily reminder works on time.", "शाम का समय चुनें (जैसे 8:00 PM) और 'टेस्ट' दबाकर पक्का करें कि बिना इंटरनेट अलर्ट समय पर बजे।"),
        ],
    },

    # ---------------- HAJIRI ----------------
    "daily-attendance-habit": {
        "thumb": "01_home",
        "shots": [
            ("01_home", "Mark Today's attendance (P, HD, PH, A) in a single tap from the top card on Lebar Book Home.", "लेबर बुक के होम पेज पर सबसे ऊपर से ही सिर्फ़ एक टैप में आज की हाजिरी (P, HD, PH, A) लगाएँ।"),
        ],
    },
    "half-day-rules": {
        "thumb": "03_day_entry",
        "shots": [
            ("03_day_entry", "Tap Half Day (HD) to automatically count 0.5 day pay, plus record any extra hours or work note for why you left early.", "आधा दिन (HD) चुनते ही 0.5 दिन की पगार अपने-आप जुड़ जाती है; नीचे नोट में कारण भी लिख दें।"),
        ],
    },
    "paid-holiday-vs-absent": {
        "thumb": "02_calendar",
        "shots": [
            ("02_calendar", "Teal PH badges mark paid holidays with full daily pay, while red A circles mark unpaid absences at ₹0.", "नीला PH पेड छुट्टी (पूरा पैसा) और लाल A बिना पगार वाली छुट्टी (₹0) कैलेंडर पर साफ़ अलग दिखाता है।"),
        ],
    },
    "bulk-mark-missed-days": {
        "thumb": "09_bulk_mark",
        "shots": [
            ("09_bulk_mark", "Keep 'Only empty days' switched on, pick dates or Last 7 Days, and fill missed days in seconds without overwriting old entries.", "'केवल खाली दिन भरें' चालू रखकर पिछले कई दिन या रविवार एक साथ भरें — पुराना डेटा बदले बिना।"),
        ],
    },
    "night-shift-which-date": {
        "thumb": "02_calendar",
        "shots": [
            ("02_calendar", "Mark each shift cleanly on its start date on the calendar so consecutive night shifts stay easy to verify.", "हर नाइट शिफ्ट को उसके शुरू होने वाली तारीख़ पर दर्ज करें ताकि कैलेंडर स्ट्रीक और हिसाब साफ़ रहे।"),
        ],
    },

    # ---------------- SALARY ----------------
    "daily-wage-vs-monthly": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Switch between Daily and Monthly wage modes and compare per-day and hourly equivalents instantly.", "दिहाड़ी और मासिक सैलरी के बीच आसानी से तुलना करें — नीचे लाइव 1 दिन और 1 घंटे का रेट दिखता है।"),
        ],
    },
    "salary-26-30-calendar-days": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Choose Calendar Days (28–31), 26 Working Days, or 30 Fixed Days so Lebar Book divides monthly salary exactly like your company.", "महीने के दिन (28–31), 26 काम के दिन या 30 दिन फिक्स में से अपनी कंपनी वाला नियम चुनें।"),
        ],
    },
    "paid-sunday-off": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Turn on Paid Sunday in Salary Setup for salaried company jobs where weekly Sunday off is paid.", "अगर कंपनी में रविवार की पेड छुट्टी मिलती है, तो सेटअप में 'रविवार पेड छुट्टी' स्विच चालू करें।"),
            ("02_calendar", "Sundays show in the calendar alongside working days so Sunday duty OT and paid offs stay crystal clear.", "कैलेंडर में रविवार अलग दिखता है ताकि पेड ऑफ़ और संडे ड्यूटी का OT साफ़ समझ आए।"),
        ],
    },
    "monthly-salary-example": {
        "thumb": "01_home",
        "shots": [
            ("01_home", "The monthly summary card breaks down Base Pay + Overtime - Advances clearly so you can verify every rupee.", "मासिक सारांश कार्ड बेस कमाई + ओवरटाइम - एडवांस का पूरा जोड़ एक नज़र में दिखाता है।"),
            ("04_ledger", "Scroll down to Salary Account to track cash/UPI salary payments and previous month carry-forward balance.", "नीचे 'पगार का हिसाब' में मिली हुई रकम (नकद/UPI) और पिछले महीने का बाकी बैलेंस देखें।"),
        ],
    },
    "piece-rate-theka-work": {
        "thumb": "03b_photo_proof",
        "shots": [
            ("03b_photo_proof", "Write work measurements (sq ft, units, slab area) in the Daily Note, attach site photos, and log every advance payment.", "दिहाड़ी या ठेका काम का नाप रोज़ 'काम का नोट' में लिखें, फ़ोटो प्रूफ जोड़ें और हर एडवांस तुरंत लिखें।"),
        ],
    },

    # ---------------- OVERTIME ----------------
    "overtime-basics": {
        "thumb": "03_day_entry",
        "shots": [
            ("03_day_entry", "Tap +1h, +2h, +3h, or half/full shift OT chips in Day Entry — overtime rupee pay calculates automatically.", "दिन की एंट्री में +1h, +2h या हाफ़/फुल शिफ्ट OT बटन दबाएँ — ओवरटाइम के पैसे अपने-आप जुड़ेंगे।"),
            ("02_calendar", "OT days show blue '+2h' badges right on the calendar and can be filtered in one tap below.", "कैलेंडर पर ही नीले रंग में '+2h' ओवरटाइम दिखता है और नीचे सिर्फ़ OT वाले दिन फ़िल्टर भी कर सकते हैं।"),
        ],
    },
    "ot-rate-from-salary": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Pick Fixed ₹/hr or let Lebar Book calculate 1x, 1.5x, or 2x OT automatically from your monthly/daily wage and shift hours.", "फिक्स ₹/घंटा डालें या 1x, 1.5x व 2x डबल OT चुनें — ऐप आपकी पगार और शिफ्ट से सही रेट निकाल लेगा।"),
        ],
    },
    "ot-in-minutes": {
        "thumb": "03b_photo_proof",
        "shots": [
            ("03b_photo_proof", "Use the +15m stepper to record exact hours like 2.75 hrs (2h 45m) — live OT preview shows ₹275 immediately.", "15-15 मिनट बढ़ाने के लिए '+15m' बटन दबाएँ — जैसे 2.75 घंटे (2 घं 45 मि) पर तुरंत ₹275 दिखेगा।"),
        ],
    },
    "ot-not-paid-what-to-do": {
        "thumb": "08_match_result",
        "shots": [
            ("08_match_result", "Compare your month with the contractor's register via QR Match — mismatched OT hours stand out clearly in red.", "ठेकेदार से हाजिरी मिलान (QR) करके देखें कि किस तारीख़ का ओवरटाइम कम या गायब है — फ़र्क लाल में दिखेगा।"),
            ("22_reports_export", "Export an A4 Contractor PDF or WhatsApp Summary Card with every OT date and timestamped photo attached.", "ठेकेदार को दिखाने के लिए हर OT तारीख़ और फ़ोटो प्रूफ वाली A4 PDF रिपोर्ट एक टैप में बनाएँ।"),
        ],
    },

    # ---------------- ADVANCE & PAYMENTS ----------------
    "salary-ledger-carry-forward": {
        "thumb": "04_ledger",
        "shots": [
            ("04_ledger", "Salary Account tracks Last Pending + This Month Net - Payments Received so you never forget an unpaid rupee.", "पगार का हिसाब पिछले बकाया और इस महीने की कमाई में से मिले पैसे घटाकर 'अभी बाकी' रकम साफ़ दिखाता है।"),
            ("05_payment_sheet", "Tap '+ Got Paid' whenever you receive cash or UPI salary and tag which work month it settles.", "जब भी नकद या UPI से पगार मिले, '+ पगार मिली' दबाकर तारीख़ व माध्यम दर्ज कर लें।"),
        ],
    },
    "kharchi-advance-tracking": {
        "thumb": "03b_photo_proof",
        "shots": [
            ("03b_photo_proof", "Enter any advance cash taken using quick ₹100 / ₹200 / ₹500 chips — Lebar Book subtracts it cleanly in live preview.", "ली गई खर्ची को ₹100 / ₹200 / ₹500 बटन से तुरंत जोड़ें — ऐप लाइव सैलरी में से इसे घटाकर दिखाएगा।"),
            ("01_home", "Monthly Kharchi Deductions sit clearly beside Overtime in the Summary Card so end-of-month cuts never surprise you.", "महीने के होम समरी कार्ड में कुल एडवांस कटौती अलग बॉक्स में साफ़ दिखती है।"),
        ],
    },
    "sending-money-home": {
        "thumb": "20_budget_goals",
        "shots": [
            ("20_budget_goals", "Track family transfers under Fixed Bills & Savings Goals in Personal Budget so your room cash never runs dry mid-month.", "पर्सनल बजट के 'तय बिल' और 'बचत गोल' में घर भेजे पैसे लिखें ताकि 20 तारीख़ के बाद जेब खाली न हो।"),
            ("04_ledger", "Check Salary Account first so you plan transfers around actual cash received, not just pending wages.", "पैसा भेजने से पहले 'पगार का हिसाब' देखें कि हाथ में सच में कितनी पगार आ चुकी है।"),
        ],
    },
    "salary-late-what-to-do": {
        "thumb": "04_ledger",
        "shots": [
            ("04_ledger", "Keep every partial payment logged in Salary Account so delayed arrears carry forward accurately month to month.", "पगार देर से या टुकड़ों में आए तो हर भुगतान लिखें — पिछला बकाया अगले महीने में अपने-आप जुड़ता रहेगा।"),
            ("22_reports_export", "Share a neat Contractor PDF statement calmly showing total earned, advances deducted, and net balance due.", "बहस की जगह ठेकेदार को पूरी कमाई, खर्ची और बकाया की साफ़ PDF रिपोर्ट भेजें।"),
        ],
    },

    # ---------------- PROOF & DISPUTES ----------------
    "photo-proof-timestamp": {
        "thumb": "03b_photo_proof",
        "shots": [
            ("03b_photo_proof", "Photos taken or picked inside Day Entry store date & time stamps right beside your work note for undeniable proof.", "दिन की एंट्री में जोड़ी गई हर साइट फ़ोटो तारीख़ व समय स्टैंप के साथ काम के नोट के पास सुरक्षित रहती है।"),
        ],
    },
    "contractor-pdf-report": {
        "thumb": "22_reports_export",
        "shots": [
            ("22_reports_export", "Open Reports and tap Contractor PDF Report to generate an itemized A4 sheet with your timestamped photos embedded.", "रिपोर्ट टैब में 'ठेकेदार के लिए PDF रिपोर्ट' दबाकर पूरी हाजिरी व फ़ोटो प्रूफ की A4 फाइल पाएँ।"),
        ],
    },
    "attendance-match-qr": {
        "thumb": "08_match_result",
        "shots": [
            ("07_match_qr", "Show My QR from Lebar Book — works 100% offline with zero internet between worker and contractor phones.", "लेबर बुक से 'मेरा QR' दिखाएँ — ठेकेदार और मज़दूर के फ़ोन बिना इंटरनेट के जुड़ सकते हैं।"),
            ("08_match_result", "Scan each other's QR to see only the exact dates that differ — instead of checking 30 entries manually.", "स्कैन करते ही ऐप बता देता है कि 26 दिन मेल खाते हैं और सिर्फ़ किस तारीख़ में फ़र्क है।"),
        ],
    },
    "salary-dispute-steps": {
        "thumb": "08_match_result",
        "shots": [
            ("08_match_result", "Let date-by-date QR comparison highlight the exact disputed days calmly without shouting over totals.", "जुबानी बहस से बेहतर है तारीख़-वार QR मिलान देखें ताकि साफ़ दिखे फ़र्क किस दिन का है।"),
            ("22_reports_export", "Attach timestamped site photo proofs in your A4 Contractor PDF if a working day is denied.", "अगर कोई दिन कट जाए तो प्रूफ फ़ोटो लगी A4 PDF रिपोर्ट भेजकर बात पक्की करें।"),
        ],
    },
    "daily-note-what-to-write": {
        "thumb": "03b_photo_proof",
        "shots": [
            ("03b_photo_proof", "Short factual notes (site zone, floor, task, who instructed OT) beside your attendance hold up weeks later.", "रोज़ काम का छोटा व सटीक नोट (ब्लॉक, मंज़िल, किसने OT कराया) लिखने से हफ़्तों बाद भी याद रहता है।"),
        ],
    },
    "leaving-job-full-final": {
        "thumb": "04_ledger",
        "shots": [
            ("04_ledger", "Review your full carry-forward Pending Balance before your last day so no previous month's arrears get left out.", "काम छोड़ने से पहले 'पगार का हिसाब' देखें ताकि पिछले महीनों का बचा बकाया भी पूरे जोड़ में रहे।"),
            ("22_reports_export", "Export both Contractor PDF and a Full .zip Backup right before handing over site badges or changing phones.", "आख़िरी दिन ठेकेदार PDF शेयर करें और अपनी सुरक्षा के लिए पूरा .zip बैकअप ज़रूर सेव कर लें।"),
        ],
    },

    # ---------------- CONTRACTOR ----------------
    "contractor-team-mode": {
        "thumb": "11_contractor_team",
        "shots": [
            ("11_contractor_team", "Manage Masons, Helpers, and Fitters together in Contractor Team Mode — mark P, HD, PH, A or +1h OT in one tap per worker.", "ठेकेदार टीम रजिस्टर में मिस्त्री, हेल्पर और कारीगरों की हाजिरी व OT अलग-अलग एक ही जगह लगाएँ।"),
        ],
    },
    "contractor-paying-workers": {
        "thumb": "11_contractor_team",
        "shots": [
            ("11_contractor_team", "Check every worker's net payable after advances and share clean WhatsApp team summaries before handing over cash.", "पगार बाँटने से पहले टीम मोड में हर कारीगर का एडवांस घटाकर बचा नेट हिसाब WhatsApp पर भेजें।"),
            ("05_payment_sheet", "Log payouts immediately with Cash/UPI tags so partial settlement records stay transparent for both sides.", "पैसे देते ही तारीख़ व माध्यम दर्ज कर लें ताकि बाद में कोई गलतफ़हमी न हो।"),
        ],
    },
    "new-site-questions": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Once you confirm daily/monthly rate, shift length, OT rule, and Sunday pay on day one, save them right into Salary Setup.", "नई साइट पर काम शुरू करने से पहले पूछी गई शर्तें — रेट, शिफ्ट घंटे, OT और संडे नियम — तुरंत सेटअप में डालें।"),
        ],
    },

    # ---------------- ROOM BOOK ----------------
    "room-expense-split-basics": {
        "thumb": "12_room_book",
        "shots": [
            ("12_room_book", "Room Book separates rent, ration, vegetables, gas, milk, and electricity and calculates each roommate's exact share automatically.", "रूम बुक किराया, राशन, सब्ज़ी, गैस, दूध और बिजली का कुल खर्च व प्रति व्यक्ति हिस्सा अपने-आप निकालती है।"),
        ],
    },
    "room-member-away": {
        "thumb": "13_room_add_expense",
        "shots": [
            ("13_room_add_expense", "When adding an expense, simply untick roommates who are away at the village so the bill splits only among those present.", "खर्चा जोड़ते समय गाँव गए रूममेट के नाम से टिक हटा दें — खर्च सिर्फ़ मौजूद लोगों में ही बँटेगा।"),
        ],
    },
    "who-pays-whom-settlement": {
        "thumb": "12_room_book",
        "shots": [
            ("12_room_book", "Minimal-transfer Settlement turns complex shared bills into 2–3 clear 'Who Pays Whom' lines with 1-tap Paid settling.", "सेटेलमेंट कार्ड उलझे हिसाब को 2–3 आसान लाइनों में बदल देता है कि किसको कितने देने हैं, और 'चुकता' दबाते ही साफ हो जाता है।"),
        ],
    },
    "room-qr-wifi-sync": {
        "thumb": "14_room_qr_sync",
        "shots": [
            ("14_room_qr_sync", "Share Room QR offline or connect on a local hotspot so every roommate sees the exact same bills with zero server login.", "रूममेट्स का QR स्कैन करें या लोकल Wi-Fi/हॉटस्पॉट से बिना इंटरनेट सबके फ़ोन में बराबर खर्च देखें।"),
        ],
    },
    "room-month-close-archive": {
        "thumb": "15_room_archive",
        "shots": [
            ("15_room_archive", "Close the month after settlement to start clean while keeping past room cycles safely archived under History.", "हिसाब चुकता होते ही महीना क्लोज़ करें — पुराने महीनों का पूरा ब्यौरा हिस्ट्री में हमेशा सुरक्षित रहेगा।"),
        ],
    },
    "room-money-rules": {
        "thumb": "12_room_book",
        "shots": [
            ("12_room_book", "Clear shared rules plus transparent category totals and settlement records keep shared rooms friendly month after month.", "तय नियमों के साथ जब हर बिल रूम बुक में साफ लिखा रहता है तो दोस्तों के बीच कभी मनमुटाव नहीं होता।"),
        ],
    },

    # ---------------- MONEY & BUDGET ----------------
    "udhaar-khata-basics": {
        "thumb": "16_udhaar",
        "shots": [
            ("16_udhaar", "Udhaar Khata keeps money You Gave (green) separate from Money Owed (red) with instant person-wise net totals.", "उधार खाता में आपने कितने पैसे दिए (हरा) और कितने देने हैं (लाल) — हर व्यक्ति का अलग व साफ़ नेट बैलेंस दिखता है।"),
            ("17_udhaar_person", "Open any person's card to see full entry history, share WhatsApp reminders, or settle in one tap.", "किसी भी नाम पर टैप करके पूरा लेन-देन देखें, WhatsApp रिमाइंडर भेजें या 1 टैप में हिसाब चुकता करें।"),
        ],
    },
    "udhaar-asking-back": {
        "thumb": "17_udhaar_person",
        "shots": [
            ("17_udhaar_person", "Instead of awkward arguments, share a clear WhatsApp ledger summary straight from the person's Udhaar Khata screen.", "सीधे पैसे माँगने में हिचक हो तो उधार खाता से दिनांक-वार WhatsApp हिसाब शेयर करके आराम से याद दिलाएँ।"),
        ],
    },
    "monthly-budget-for-workers": {
        "thumb": "19_budget",
        "shots": [
            ("19_budget", "Personal Budget auto-syncs your Lebar Book earnings and Room Book share so your monthly spending breakdown stays accurate automatically.", "पर्सनल बजट आपकी लेबर कमाई और रूम खर्च को अपने-आप जोड़कर महीने का असली खर्च व बचत प्रतिशत दिखाता है।"),
            ("20_budget_goals", "Manage fixed monthly bills, family transfers, and long-term savings goals right below the category chart.", "ब्रेकडाउन के ठीक नीचे तय मासिक बिल, घर भेजने का खर्च और बचत गोल (गुल्लक) संभालें।"),
        ],
    },
    "daily-safe-spend": {
        "thumb": "19_budget",
        "shots": [
            ("19_budget", "Daily Safe Spend divides your remaining monthly budget by days left — giving one crystal-clear daily spending limit.", "'दैनिक सीमा' (Daily Safe Spend) आपके बचे बजट और बचे दिनों के हिसाब से आज की सुरक्षित खर्च सीमा दिखाता है।"),
        ],
    },
    "savings-goal-small": {
        "thumb": "20_budget_goals",
        "shots": [
            ("20_budget_goals", "Create a Gullak Savings Goal (house roof, bike, wedding) and tap +₹500 whenever you set aside extra cash.", "घर की छत, शादी या किसी बड़े काम के लिए गुल्लक गोल बनाएँ और हर बचत पर +₹500 जोड़ते जाएँ।"),
        ],
    },
    "fixed-bills-recharge": {
        "thumb": "20_budget_goals",
        "shots": [
            ("20_budget_goals", "Add recurring due dates like Mobile Recharge, Rent, EMI, or Parents Support under Fixed Bills so they never ambush your cashflow.", "मोबाइल रिचार्ज, कमरे का किराया और माँ-बाप खर्च को 'तय बिल' में जोड़कर पहले से बजट रिज़र्व रखें।"),
        ],
    },
    "shopping-checklist-room": {
        "thumb": "18_checklist",
        "shots": [
            ("18_checklist", "Build grocery & site-tool checklists with 1-tap chips (+Atta, +Rice, +Dal), share before buying, and push totals straight to Room Book.", "आटा-दाल जैसे जल्दी चिप्स से चेकलिस्ट बनाएँ, ख़रीदारी शेयर करें और बिल को सीधे रूम बुक में भेज दें।"),
        ],
    },

    # ---------------- WORKER BASICS / RIGHTS ----------------
    "eshram-card": {
        "thumb": "22_reports_export",
        "shots": [
            ("22_reports_export", "Keep monthly PDF attendance logs organized across sites so proof of work history and earnings is always ready when registering benefits.", "अलग-अलग साइट का पूरा काम और कमाई का PDF रिकॉर्ड फ़ोन में रखें — सरकारी योजनाओं व प्रूफ में काम आता है।"),
        ],
    },
    "minimum-wage-check": {
        "thumb": "10_salary_setup",
        "shots": [
            ("10_salary_setup", "Enter your promised pay inside Salary Setup to verify the true per-day rate and hourly OT equivalent against state minimum wages.", "अपनी तय दिहाड़ी या मासिक सैलरी सेटअप में डालकर असली प्रति दिन व प्रति घंटे का रेट राज्य न्यूनतम मज़दूरी से मिलाएँ।"),
        ],
    },
    "pf-esi-basics": {
        "thumb": "04_ledger",
        "shots": [
            ("04_ledger", "Track your gross earned wages alongside actual bank/UPI received salary in Salary Account so PF/ESI deductions match what hits your account.", "पगार के हिसाब में कुल कमाई और खाते में आई असली रकम का अंतर देखें ताकि PF/ESI कटौती की जांच आसान हो।"),
        ],
    },
    "construction-worker-board": {
        "thumb": "22_reports_export",
        "shots": [
            ("22_reports_export", "Welfare Boards typically ask for 90+ days of construction work proof — export organized monthly Contractor PDFs for every site you worked.", "लेबर कल्याण बोर्ड में 90 दिन का काम दिखाने के लिए हर महीने की साइट-वार PDF रिपोर्ट सहेजकर रखें।"),
        ],
    },
    "site-safety-basics": {
        "thumb": "03b_photo_proof",
        "shots": [
            ("03b_photo_proof", "If an unsafe condition or site injury happens, photograph it with timestamp proof and note the exact time and supervisor inside Day Entry.", "साइट पर कोई ख़तरा या चोट लगे तो तुरंत टाइमस्टैंप फ़ोटो प्रूफ लें और एंट्री के नोट में समय व विवरण लिखें।"),
        ],
    },
}
