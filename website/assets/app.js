(function () {
  "use strict";

  const I18N = {
    en: {
      brand_name: "Lebar Book",
      nav_features: "Modules",
      nav_screens: "Screens",
      nav_download: "Download",
      nav_privacy: "Privacy Policy",
      nav_terms: "Terms",
      hero_release: "Release v1.0.9+25 • Offline-First Android",
      hero_title: "Work ledger, room splits, and udhaar — without internet.",
      hero_lead:
        "Built for factory teams, construction sites, contractors, and shared rooms. Record attendance, overtime, timestamped proof photos, room expenses, and personal udhaar entirely offline in Hindi or English.",
      btn_download_apk: "Download APK (v1.0.9+25)",
      btn_verify_sha: "Verify SHA-256",
      btn_play_soon: "Google Play (Preparing)",
      spec_pkg_lbl: "Package ID",
      spec_sdk_lbl: "Android Support",
      spec_size_lbl: "Universal APK Size",
      spec_model_lbl: "Business Model",
      spec_model_val: "Free • Zero Ads",
      tab_home: "Hajiri Home",
      tab_cal: "Calendar",
      tab_day: "OT & Proof",
      tab_room: "Room Book",
      tab_udhaar: "Udhaar",
      tab_check: "Checklist",
      tab_reports: "Reports",
      tab_settings: "Settings",
      mod_title: "Four practical books inside one offline app",
      mod_sub:
        "Every record lives in fast on-device Hive storage with snapshot rates so old monthly settlements never shift when your wage changes.",
      m1_badge: "Attendance & Payroll",
      m1_title: "Lebar Book — Daily Hajiri, OT & Proof",
      m1_desc:
        "Mark today's duty in one tap, log fractional overtime and cash advances, and lock proof photos with automatic time and date stamps.",
      m1_p1: "Present (P), Half Day (HD), Paid Off (PH), Absent (A) + Bulk Mark",
      m1_p2: "Daily Wage & Monthly Salary modes (26d, 30d, or calendar days)",
      m1_p3: "Fixed ₹/hr OT, 1x / 1.5x / 2x multipliers & per-day custom rate overrides",
      m1_p4: "Timestamped camera/gallery photos resized & stamped off the UI thread",
      m1_p5: "Cash advance (Kharchi) deduction with live net payable calculation",
      m1_p6: "Contractor Team Mode to manage attendance & payroll for multiple workers",
      m2_badge: "Roommates & P2P Sync",
      m2_title: "Room Book — Shared Expenses & QR Sync",
      m2_desc:
        "Track ration, sabzi, gas, electricity, and room rent together. Exclude roommates away in their village and sync across phones over QR or local Wi-Fi.",
      m2_p1: "Equal or custom per-expense member split checkboxes",
      m2_p2: "Paise-accurate greedy minimum-transfer settlement list",
      m2_p3: "Offline QR snapshot transfer (LBROOM1) with no internet server",
      m2_p4: "Two-way Wi-Fi / Hotspot LAN sync (LBSYNC1) merging edits & bill photos",
      m2_p5: "One-tap Paid / Chuktah recording and WhatsApp summary cards",
      m2_p6: "Close & archive finished months while keeping room members active",
      m3_badge: "Daily Tools Tab",
      m3_title: "Udhaar Khata & Smart Shopping Checklist",
      m3_desc:
        "Keep clean personal loan ledgers for workers or shops and build quick ration or site material lists that convert into Room expenses in one tap.",
      m3_p1: "Given vs Received udhaar tracking with normalized quick contacts",
      m3_p2: "Green 'To Receive' and red 'To Give' per-person balance filters",
      m3_p3: "Full settlement confirmation button & WhatsApp statement export",
      m3_p4: "One-tap Indian ration & hardware picks with estimated ₹ totals",
      m3_p5: "Category tags (Ration, Veg, Site Tools, Other) & progress bar",
      m3_p6: "Send bought checklist items straight into active Room Book expenses",
      m4_badge: "Analytics, Widgets & Vault",
      m4_title: "Reports, Home Widgets & Encrypted Zip Backup",
      m4_desc:
        "Review 12-week work consistency, generate contractor-ready PDF sheets with embedded proofs, and safeguard records with biometrics and local backups.",
      m4_p1: "12-week activity heatmap, streak counters & attendance percentage",
      m4_p2: "Earnings vs Room Spend vs Advance grouped trend charts (1M to 1Y)",
      m4_p3: "Contractor A4 PDF export embedding attendance table & proof photos",
      m4_p4: "Android Home Screen widgets (Attendance & Room) + 4 app-icon shortcuts",
      m4_p5: "Biometric / 4-digit PIN app lock & offline 8:00 PM daily reminder",
      m4_p6: "Complete .zip archive export & restore including all proof & bill photos",
      gal_title: "Real screens from v1.0.9",
      gal_sub:
        "Captured directly from the compiled Flutter widget tree with live Hindi numerals and dark-surface contrast.",
      gal_c1: "Home — One-tap Hajiri & Live Salary",
      gal_c2: "Streak Calendar & Bulk Mark",
      gal_c3: "Overtime, Advance & Proof Entry",
      gal_c4: "Room Book Expenses & Settlement",
      gal_c5: "Udhaar Khata Ledger",
      gal_c6: "Shopping & Site Checklist",
      gal_c7: "12-Week Heatmap & Analytics",
      gal_c8: "Biometric Lock, Widgets & Zip Backup",
      dl_title: "Verified release & Play Store compliance",
      dl_sub:
        "Verify every APK download against GitHub's official SHA-256 digest and inspect every Android permission declared in our manifest.",
      dl_box_title: "Official Release Verification",
      dl_box_desc:
        "Signed with our permanent release keystore (com.procsctools.lebarbook). Verify checksum after downloading LebarBook.apk (86,318,114 bytes / 82.3 MiB).",
      btn_copy_sha: "Copy SHA-256 Checksum",
      btn_github_release: "Open GitHub Release v1.0.9+25",
      perm_box_title: "Declared Android Permissions",
      perm_box_desc:
        "Exact <uses-permission> entries from AndroidManifest.xml. None collect or sell data.",
      perm_col_perm: "Permission",
      perm_col_why: "Why Lebar Book Declares It",
      p_camera: "Capture attendance proof photos, expense bills, and scan Room Book QR codes.",
      p_bio: "Unlock optional on-device fingerprint/PIN privacy protection (local_auth).",
      p_notif: "Deliver optional 8:00 PM offline local daily attendance reminders.",
      p_net: "Check GitHub Releases API for app updates (plus local Wi-Fi P2P room sync).",
      p_install: "Used only in direct GitHub APK builds for in-app OTA APK installation.",
      play_note_text:
        "Google Play compliance note: REQUEST_INSTALL_PACKAGES is declared in the GitHub APK manifest for self-updates and will be stripped in the Google Play Store .aab flavor since Google Play manages app updates natively.",
      foot_copy:
        "Lebar Book (com.procsctools.lebarbook) · Built by Jitendra Kumar · Free, Offline & Zero Ads.",
      privacy_kicker: "Legal & Google Play Data Safety",
      privacy_title: "Privacy Policy",
      privacy_intro:
        "Lebar Book (\"लेबर बुक\") is engineered as a 100% offline-first Android utility. Your attendance logs, salary rates, overtime calculations, proof photos, room expenses, shopping checklists, and Udhaar Khata records live strictly inside private local storage on your device.",
      privacy_h2_1: "1. Zero Data Collection & Zero Tracking",
      privacy_p1:
        "We do not collect, transmit, store on external servers, or sell any personal data. There are no login accounts, no advertising SDKs, and no behavioral analytics trackers inside the app.",
      privacy_h2_2: "2. Exact Permissions & On-Device Usage",
      privacy_li_cam:
        "Camera (CAMERA): Used strictly when you capture site attendance proofs, bill images, or scan a roommate's offline QR code. Proof images are compressed and stamped locally.",
      privacy_li_bio:
        "Biometric (USE_BIOMETRIC): Used locally through Android's secure biometric prompt when you enable App Lock.",
      privacy_li_notif:
        "Notifications (POST_NOTIFICATIONS): Used strictly to trigger optional local offline reminders (default 8:00 PM) via Android AlarmManager.",
      privacy_li_net:
        "Internet (INTERNET): Used only when you check api.github.com/repos/igjitendra/Lebar/releases/latest for version updates. Local Wi-Fi sync connects strictly peer-to-peer between phones on the same Wi-Fi/Hotspot network without cloud servers.",
      privacy_li_pkg:
        "Install Packages (REQUEST_INSTALL_PACKAGES): Present only in direct GitHub APK builds so you can install downloaded .apk updates cleanly; not intended for Google Play Store AAB distribution.",
      privacy_h2_3: "3. Backups, Sharing & Data Deletion",
      privacy_p3:
        "You hold complete control over your records. Export a full .zip backup (including database boxes and proof photos) anytime from Settings, share PDF/WhatsApp summaries explicitly, or clear app storage / uninstall to permanently erase all local data.",
      privacy_h2_4: "4. Contact & Policy Updates",
      privacy_p4:
        "For privacy questions or support, email developer Jitendra Kumar at Jitendraeditiz@gmail.com or open an issue on GitHub (igjitendra/Lebar).",
      terms_kicker: "Software Usage & Disclaimer",
      terms_title: "Terms of Use",
      terms_intro:
        "By downloading or using Lebar Book (com.procsctools.lebarbook), you agree to these straightforward offline utility terms.",
      terms_h2_1: "1. Personal Ledger & Calculator Tool",
      terms_p1:
        "Lebar Book helps workers, contractors, and roommates track attendance, overtime, split expenses, and udhaar balances locally. Calculations follow formulas you configure (Daily/Monthly rate, OT multiplier, and split selections). Always verify totals against site registers before final payroll or cash settlements.",
      terms_h2_2: "2. Not a Financial or Banking Service",
      terms_p2:
        "This app does not process payments, hold funds, provide loans, or act as a certified accounting or tax platform. Marked 'Paid' entries and Udhaar records are personal memory aids only.",
      terms_h2_3: "3. Local Data & Backup Responsibility",
      terms_p3:
        "Because Lebar Book stores everything offline with zero cloud servers, losing or wiping your phone without exporting a .zip backup means records cannot be recovered remotely. Keep regular backups inside Google Drive or safe storage via Settings → Backup.",
      terms_h2_4: "4. Contact",
      terms_p4:
        "Questions or feedback? Contact Jitendra Kumar at Jitendraeditiz@gmail.com.",
      err_title: "Page not found on Lebar Book",
      err_desc:
        "The page you requested does not exist or moved. Return to the main overview or open our Google Play Privacy Policy.",
      btn_go_home: "Back to Home",
    },
    hi: {
      brand_name: "लेबर बुक",
      nav_features: "फीचर्स",
      nav_screens: "स्क्रीनशॉट",
      nav_download: "डाउनलोड",
      nav_privacy: "प्राइवेसी पॉलिसी",
      nav_terms: "नियम व शर्तें",
      hero_release: "रिलीज़ v1.0.9+25 • 100% ऑफ़लाइन Android",
      hero_title: "हाजिरी, ओवरटाइम, रूम खर्च और उधार — बिना इंटरनेट के।",
      hero_lead:
        "फैक्ट्री वर्कर्स, कंस्ट्रक्शन लेबर, ठेकेदारों और रूममेट्स के लिए बनाया गया डिजिटल रजिस्टर। अपनी पगार, तारीख-समय वाली प्रूफ फोटो, रूम का हिसाब और उधार खाता सीधे फोन में रखें।",
      btn_download_apk: "APK डाउनलोड करें (v1.0.9+25)",
      btn_verify_sha: "SHA-256 जांचें",
      btn_play_soon: "Google Play (तैयारी में)",
      spec_pkg_lbl: "पैकेज ID",
      spec_sdk_lbl: "Android सपोर्ट",
      spec_size_lbl: "APK फाइल साइज़",
      spec_model_lbl: "चार्ज व विज्ञापन",
      spec_model_val: "100% फ्री • बिना Ads",
      tab_home: "हाजिरी होम",
      tab_cal: "कैलेंडर",
      tab_day: "OT व प्रूफ",
      tab_room: "रूम बुक",
      tab_udhaar: "उधार खाता",
      tab_check: "चेकलिस्ट",
      tab_reports: "रिपोर्ट",
      tab_settings: "सेटिंग्स",
      mod_title: "एक ही ऑफ़लाइन ऐप में 4 ज़रूरी हिसाब किताब",
      mod_sub:
        "सारा डेटा आपके फोन के सुरक्षित लोकल Hive स्टोरेज में रहता है — पुरानी तारीखों का सैलरी रेट कभी नहीं बिगड़ता।",
      m1_badge: "हाजिरी और पगार",
      m1_title: "लेबर बुक — रोज़ की हाजिरी, OT और फोटो प्रूफ",
      m1_desc:
        "1 टैप में आज की हाजिरी लगाएँ, ओवरटाइम घंटे व एडवांस लिखें और काम की फोटो पर अपने आप तारीख-समय छपवाएँ।",
      m1_p1: "हाजिर (P), आधा दिन (HD), पेड ऑफ (PH), छुट्टी (A) + 1 साथ (Bulk) मार्क",
      m1_p2: "दिहाड़ी व मासिक सैलरी मोड (26 दिन, 30 दिन या कैलेंडर दिन)",
      m1_p3: "फिक्स प्रति घंटा OT, 1x / 1.5x / 2x रेट और कस्टम दिन-रेट बदलाव",
      m1_p4: "कैमरा/गैलरी फोटो पर ऑटो Timestamp वॉटरमार्क और बैकग्राउंड कंप्रेशन",
      m1_p5: "खर्ची / एडवांस कटौती और तुरंत लाइव बकाया सैलरी गणना",
      m1_p6: "ठेकेदार टीम मोड: अपने नीचे कई मजदूरों की अलग हाजिरी व सैलरी संभालें",
      m2_badge: "रूममेट्स व ऑफ़लाइन सिंक",
      m2_title: "रूम बुक — राशन, किराया और QR लाइव सिंक",
      m2_desc:
        "राशन, सब्ज़ी, गैस, बिजली व किराया लिखें। जो सदस्य गांव गया है उसे अनचेक करें और बिना इंटरनेट QR या Wi-Fi से सबके फोन में सिंक करें।",
      m2_p1: "सभी सदस्यों में बराबर या कस्टम खर्चा बांटने का विकल्प",
      m2_p2: "कम से कम लेन-देन में साफ हिसाब — किसको किसको कितने रुपये देने हैं",
      m2_p3: "बिना इंटरनेट के QR स्कैन (LBROOM1) से रूम हिसाब शेयर करें",
      m2_p4: "Wi-Fi / Hotspot 2-वे लाइव सिंक (LBSYNC1) बदलाव व बिल फोटो सहित",
      m2_p5: "चुकता (Paid) बटन और WhatsApp टेक्स्ट व इमेज कार्ड शेयर",
      m2_p6: "महीना क्लोज़ कर हिस्ट्री में सेव करें और नए महीने की शुरुआत करें",
      m3_badge: "डेली टूल्स टैब",
      m3_title: "उधार खाता और स्मार्ट खरीददारी चेकलिस्ट",
      m3_desc:
        "मजदूरों, दोस्तों या दुकान के उधार लेन-देन लिखें और राशन-साइट सामान की चेकलिस्ट बनाकर सीधे रूम बुक खर्चे में जोड़ें।",
      m3_p1: "उधार दिया और जमा/मिला का साफ रिकॉर्ड — टीम व रूम से क्विक नाम",
      m3_p2: "हरे 'लेना है' और लाल 'देना है' फ़िल्टर व नाम खोजने की सुविधा",
      m3_p3: "एक टैप में 'चुकता (हिसाब बराबर)' बटन व WhatsApp स्टेटमेंट भेजें",
      m3_p4: "आटा, दाल, तेल, सीमेंट जैसे 1-टैप क्विक टैग्स व अनुमानित खर्च ₹",
      m3_p5: "राशन, सब्ज़ी, साइट सामान कैटेगरी टैग्स और प्रोग्रेस बार",
      m3_p6: "खरीदे गए आइटम 1 ही टैप में रूम बुक खर्चे में जोड़ने की सुविधा",
      m4_badge: "रिपोर्ट, विजेट और सुरक्षा",
      m4_title: "एडवांस रिपोर्ट, होम स्क्रीन विजेट व .zip बैकअप",
      m4_desc:
        "12-सप्ताह का हीटमैप, 6-माह कमाई ग्राफ और ठेकेदार को भेजने के लिए फोटो प्रूफ सहित PDF रिपोर्ट पाएँ।",
      m4_p1: "12-सप्ताह हाजिरी हीटमैप, लगातार काम (Streak) और उपस्थिति प्रतिशत",
      m4_p2: "1 माह से 1 साल तक कमाई बनाम रूम खर्च और एडवांस ग्राफ",
      m4_p3: "ठेकेदार के लिए हाजिरी टेबल व फोटो प्रूफ वाली A4 PDF रिपोर्ट",
      m4_p4: "फोन होम स्क्रीन के लिए लाइव हाजिरी व रूम विजेट + 4 क्विक शॉर्टकट",
      m4_p5: "फ़िंगरप्रिंट / 4-अंक PIN ऐप लॉक और शाम 8 बजे ऑफ़लाइन रिमाइंडर",
      m4_p6: "सभी फोटो व रिकॉर्ड सहित पूरा .zip डेटा बैकअप और रिस्टोर",
      gal_title: "ऐप के असली स्क्रीनशॉट (v1.0.9)",
      gal_sub:
        "बिना किसी एडिटिंग के सीधे असली ऐप इंटरफ़ेस से लिए गए स्क्रीनशॉट।",
      gal_c1: "होम — 1-टैप हाजिरी व सैलरी",
      gal_c2: "स्ट्रीक कैलेंडर व एक साथ मार्किंग",
      gal_c3: "OT घंटे, एडवांस व फोटो प्रूफ",
      gal_c4: "रूम बुक खर्चा व सेटलमेंट",
      gal_c5: "उधार / खाता बुक लेज़र",
      gal_c6: "खरीददारी व साइट चेकलिस्ट",
      gal_c7: "सालाना हीटमैप व कमाई ग्राफ",
      gal_c8: "ऐप लॉक, विजेट्स व .zip बैकअप",
      dl_title: "वेरिफ़ाइड डाउनलोड और Play Store जानकारी",
      dl_sub:
        "APK डाउनलोड करने के बाद नीचे दिए गए SHA-256 से जांच करें और ऐप द्वारा इस्तेमाल की जाने वाली Android अनुमतियों की पूरी जानकारी पढ़ें।",
      dl_box_title: "ऑफ़िशियल रिलीज़ वेरिफ़िकेशन",
      dl_box_desc:
        "स्थायी रिलीज़ कीस्टोर (com.procsctools.lebarbook) से साइन किया गया यूनिवर्सल APK (86,318,114 बाइट्स / 82.3 MiB)।",
      btn_copy_sha: "SHA-256 कॉपी करें",
      btn_github_release: "GitHub Release v1.0.9+25 खोलें",
      perm_box_title: "घोषित Android अनुमतियाँ (Permissions)",
      perm_box_desc:
        "AndroidManifest.xml में दर्ज सभी वास्तविक अनुमतियाँ — कोई डेटा सर्वर पर नहीं जाता।",
      perm_col_perm: "अनुमति (Permission)",
      perm_col_why: "किस काम के लिए उपयोग",
      p_camera: "हाजिरी फोटो प्रूफ, बिल फोटो खींचने और Room Book QR कोड स्कैन करने के लिए।",
      p_bio: "ऐप लॉक चालू करने पर फ़िंगरप्रिंट से सुरक्षा के लिए (local_auth)।",
      p_notif: "शाम 8 बजे बिना इंटरनेट लोकल हाजिरी रिमाइंडर दिखाने के लिए।",
      p_net: "GitHub Releases से ऐप अपडेट जांचने के लिए (रूम सिंक लोकल Wi-Fi पर ही होता है)।",
      p_install: "सीधे GitHub APK में इन-ऐप अपडेट इंस्टॉल करने के लिए।",
      play_note_text:
        "Play Store अनुपालन नोट: REQUEST_INSTALL_PACKAGES केवल डायरेक्ट GitHub APK बिल्ड के लिए है; Google Play Store के .aab बिल्ड से इसे हटाया जाता है क्योंकि Play Store अपडेट खुद देता है।",
      foot_copy:
        "Lebar Book (com.procsctools.lebarbook) · Jitendra Kumar · 100% फ्री, ऑफ़लाइन और विज्ञापन-मुक्त।",
      privacy_kicker: "कानूनी जानकारी व Google Play Data Safety",
      privacy_title: "प्राइवेसी पॉलिसी (Privacy Policy)",
      privacy_intro:
        "लेबर बुक (Lebar Book) पूरी तरह ऑफ़लाइन-फर्स्ट Android ऐप है। आपकी हाजिरी, सैलरी रेट, ओवरटाइम, फोटो प्रूफ, रूम खर्चे, चेकलिस्ट और उधार खाता डेटा सिर्फ आपके फोन के लोकल स्टोरेज में सुरक्षित रहता है।",
      privacy_h2_1: "1. शून्य डेटा संग्रह और शून्य ट्रैकिंग",
      privacy_p1:
        "हम आपका कोई भी व्यक्तिगत डेटा इकट्ठा, सर्वर पर अपलोड या किसी तीसरे पक्ष के साथ साझा नहीं करते हैं। ऐप में कोई लॉगिन अकाउंट, कोई विज्ञापन (Ads) SDK और कोई एनालिटिक्स ट्रैकर नहीं है।",
      privacy_h2_2: "2. अनुमतियों का सटीक उपयोग",
      privacy_li_cam:
        "कैमरा (CAMERA): केवल तब उपयोग होता है जब आप काम की प्रूफ फोटो, बिल फोटो या Room Book QR कोड स्कैन करते हैं।",
      privacy_li_bio:
        "बायोमेट्रिक (USE_BIOMETRIC): आपके द्वारा ऐप लॉक चालू करने पर फोन के फ़िंगरप्रिंट सिस्टम से लॉक खोलने के लिए।",
      privacy_li_notif:
        "नोटिफिकेशन (POST_NOTIFICATIONS): फोन में ऑफ़लाइन चलने वाले शाम 8 बजे के हाजिरी रिमाइंडर के लिए।",
      privacy_li_net:
        "इंटरनेट (INTERNET): केवल GitHub पर नया वर्ज़न अपडेट जांचने के लिए। रूम बुक Wi-Fi सिंक बिना इंटरनेट के सिर्फ एक ही Wi-Fi/Hotspot से जुड़े फोनों के बीच होता है।",
      privacy_li_pkg:
        "पैकेज इंस्टॉल (REQUEST_INSTALL_PACKAGES): केवल GitHub APK यूज़र्स को इन-ऐप अपडेट इंस्टॉल करने के लिए; Play Store वर्ज़न में इसकी आवश्यकता नहीं होती।",
      privacy_h2_3: "3. बैकअप, शेयरिंग और डेटा डिलीट",
      privacy_p3:
        "आपके डेटा पर 100% नियंत्रण आपका है। सेटिंग्स से कभी भी पूरा .zip बैकअप निकालें, अपनी मर्ज़ी से WhatsApp/PDF भेजें, या ऐप का डेटा क्लियर / अनइंस्टॉल करके सारा रिकॉर्ड हमेशा के लिए हटा दें।",
      privacy_h2_4: "4. संपर्क और सहायता",
      privacy_p4:
        "प्राइवेसी से जुड़े किसी भी सवाल के लिए डेवलपर Jitendra Kumar से Jitendraeditiz@gmail.com पर ईमेल करें या GitHub (igjitendra/Lebar) पर संपर्क करें।",
      terms_kicker: "उपयोग की शर्तें व अस्वीकरण",
      terms_title: "नियम और शर्तें (Terms of Use)",
      terms_intro:
        "Lebar Book (com.procsctools.lebarbook) डाउनलोड या उपयोग करने पर नीचे दिए गए सरल नियम लागू होते हैं।",
      terms_h2_1: "1. व्यक्तिगत हिसाब और कैलकुलेटर सहायता",
      terms_p1:
        "यह ऐप वर्कर, ठेकेदार और रूममेट्स को हाजिरी, ओवरटाइम, खर्चे और उधार रिकॉर्ड रखने में मदद करता है। सभी गणनाएँ आपके द्वारा सेट रेट के आधार पर होती हैं — अंतिम सैलरी या नकद लेन-देन से पहले कृपया खुद भी मिलान करें।",
      terms_h2_2: "2. कोई बैंकिंग या वित्तीय सेवा नहीं",
      terms_p2:
        "Lebar Book कोई ऑनलाइन पेमेंट, UPI वॉलेट, लोन या बैंक सेवा प्रदान नहीं करता है। ऐप में दर्ज उधार व चुकता एंट्री केवल व्यक्तिगत रिकॉर्ड के लिए हैं।",
      terms_h2_3: "3. डेटा बैकअप की जिम्मेदारी",
      terms_p3:
        "सारा डेटा केवल आपके फोन में ऑफ़लाइन रहता है (कोई क्लाउड सर्वर नहीं है)। फोन खोने या रीसेट होने से पहले सेटिंग्स से नियमित .zip बैकअप सेव करना सुरक्षित रहेगा।",
      terms_h2_4: "4. संपर्क",
      terms_p4:
        "सहायता या सुझाव के लिए ईमेल करें: Jitendraeditiz@gmail.com",
      err_title: "यह पेज उपलब्ध नहीं है",
      err_desc:
        "आप जो पेज खोलना चाहते हैं वह मौजूद नहीं है। मुख्य पेज पर जाएँ या हमारी प्राइवेसी पॉलिसी पढ़ें।",
      btn_go_home: "होम पेज पर जाएँ",
    },
  };

  function getInitialLang() {
    try {
      const params = new URLSearchParams(window.location.search);
      const q = params.get("lang");
      if (q === "hi" || q === "en") return q;
      const saved = window.localStorage.getItem("lebar_lang");
      if (saved === "hi" || saved === "en") return saved;
    } catch (_) {}
    const navLang = (navigator.language || "").toLowerCase();
    return navLang.startsWith("hi") ? "hi" : "en";
  }

  function applyLang(lang) {
    const safeLang = lang === "hi" ? "hi" : "en";
    const dict = I18N[safeLang];
    document.documentElement.lang = safeLang;

    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const key = el.getAttribute("data-i18n");
      if (key && dict[key] !== undefined) {
        el.textContent = dict[key];
      }
    });

    document.querySelectorAll(".lang-btn[data-lang]").forEach((btn) => {
      const active = btn.getAttribute("data-lang") === safeLang;
      btn.setAttribute("aria-pressed", active ? "true" : "false");
    });

    try {
      window.localStorage.setItem("lebar_lang", safeLang);
    } catch (_) {}
  }

  function initLang() {
    applyLang(getInitialLang());
    document.querySelectorAll(".lang-btn[data-lang]").forEach((btn) => {
      btn.addEventListener("click", () => {
        applyLang(btn.getAttribute("data-lang"));
      });
    });
  }

  function initScreenSwitcher() {
    const heroImg = document.getElementById("hero-screen-img");
    const tabs = document.querySelectorAll(".screen-tab[data-src]");
    if (!heroImg || tabs.length === 0) return;

    tabs.forEach((tab) => {
      tab.addEventListener("click", () => {
        const src = tab.getAttribute("data-src");
        if (!src) return;
        heroImg.setAttribute("src", src);
        heroImg.setAttribute("alt", tab.textContent.trim());
        tabs.forEach((t) =>
          t.setAttribute("aria-selected", t === tab ? "true" : "false")
        );
      });
    });
  }

  function initCopyHash() {
    const btn = document.getElementById("copy-sha-btn");
    const hashEl = document.getElementById("sha256-value");
    const toast = document.getElementById("toast-msg");
    if (!btn || !hashEl) return;

    btn.addEventListener("click", async () => {
      const val = hashEl.textContent.trim();
      try {
        await navigator.clipboard.writeText(val);
        if (toast) {
          toast.textContent =
            document.documentElement.lang === "hi"
              ? "SHA-256 कॉपी हो गया ✓"
              : "SHA-256 copied to clipboard";
          toast.classList.add("show");
          window.setTimeout(() => toast.classList.remove("show"), 2200);
        }
      } catch (_) {}
    });
  }

  function initMobileMenu() {
    const toggle = document.getElementById("mobile-menu-btn");
    const nav = document.getElementById("site-nav");
    if (!toggle || !nav) return;
    toggle.addEventListener("click", () => {
      const open = nav.classList.toggle("open");
      toggle.setAttribute("aria-expanded", open ? "true" : "false");
    });
    nav.querySelectorAll("a").forEach((a) => {
      a.addEventListener("click", () => {
        nav.classList.remove("open");
        toggle.setAttribute("aria-expanded", "false");
      });
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    initLang();
    initScreenSwitcher();
    initCopyHash();
    initMobileMenu();
  });
})();
