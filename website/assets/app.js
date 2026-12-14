(function () {
  "use strict";

  const I18N = {
    en: {
      brand_name: "Lebar Book",
      nav_features: "Features",
      nav_screens: "Screenshots",
      nav_support: "Support",
      nav_privacy: "Privacy Policy",
      nav_terms: "Terms",
      hero_title: "Work ledger, room splits, and udhaar — without internet.",
      hero_lead:
        "Track daily attendance, overtime salary, timestamped proof photos, roommate expenses, shopping checklists, and personal udhaar completely offline in Hindi or English.",
      btn_download_apk: "Download Android APK (v1.0.10)",
      btn_view_screens: "View Screenshots",
      hero_meta: "Free · No Subscriptions · Works 100% Offline (Android 7.0+)",
      tab_home: "Hajiri",
      tab_room: "Room Book",
      tab_udhaar: "Udhaar",
      tab_reports: "Reports",
      mod_title: "Everything workers & roommates need",
      mod_sub:
        "Simple enough for 1-tap daily marking, accurate enough for monthly settlements without contractor disputes.",
      m1_badge: "Lebar Book",
      m1_title: "Hajiri, Overtime & Photo Proof",
      m1_desc:
        "Mark Present, Half Day, Paid Holiday, or Absent in one tap. Calculate daily or monthly payroll, 1x/1.5x/2x OT rates, cash advances, contractor worker teams, and timestamped photo proofs.",
      m2_badge: "Room Book",
      m2_title: "Room Expenses & QR Live Sync",
      m2_desc:
        "Log ration, vegetables, gas, and rent together. Exclude roommates away in the village, see exact \"who owes whom\" settlements, and sync across phones via QR scan or Wi-Fi.",
      m3_badge: "Tools Hub",
      m3_title: "Udhaar Khata & Shopping Checklist",
      m3_desc:
        "Keep clear given/received loan ledgers with one-tap Full Settle and WhatsApp share, plus quick shopping checklists that send bought items straight into Room Book.",
      m4_badge: "Reports & Vault",
      m4_title: "PDF Export, Widgets & Backup",
      m4_desc:
        "View 12-week heatmaps and earnings vs spend charts, send Contractor PDF reports with photos, pin Home Screen widgets, and keep data safe with PIN/Fingerprint lock and .zip backups.",
      gal_title: "App Screenshots",
      gal_sub: "Clean dark interface built for bright sites and night rooms alike.",
      gal_c1: "1-Tap Hajiri & Salary",
      gal_c2: "Calendar & Bulk Mark",
      gal_c3: "OT, Advance & Proof",
      gal_c4: "Room Split & Settle",
      gal_c5: "Udhaar Khata Ledger",
      gal_c6: "Shopping Checklist",
      gal_c7: "Heatmap & PDF Reports",
      gal_c8: "Lock, Widgets & Backup",
      foot_copy:
        "Lebar Book (com.procsctools.lebarbook) · Built by Jitendra Kumar · Free, Offline-First & Zero Subscriptions.",
      support_kicker: "Help Center & Direct Support",
      support_title: "Support & Contact",
      support_intro:
        "Need help with attendance wage modes, Room Book QR/Wi-Fi sync, .zip backup restore, or Play Store compliance? Contact us directly by email or check the offline guides below.",
      support_card_title: "Official Support Desk",
      support_card_desc:
        "Write to contact@procsctools.in with your app version (found in Settings), phone model, and a short description or screenshot. Typical response window is 24 to 48 hours.",
      support_btn_email: "Email contact@procsctools.in",
      support_btn_copy: "Copy Email Address",
      support_h2_guides: "1. Quick Offline Guides & Troubleshooting",
      support_g1:
        "Backup & Phone Transfer: Open Reports tab -> Settings -> Export Backup (.zip) and save the archive in Google Drive or another folder before changing phones. All proof photos and ledgers restore offline.",
      support_g2:
        "Room Book QR Scan & Wi-Fi Sync: Connect roommates to the same Wi-Fi router or one person's mobile hotspot, then open Room Book -> QR / Live Sync to share expenses across phones without internet.",
      support_g3:
        "Salary & Overtime Setup: Tap the rate pill on the Lebar Book top bar to choose Daily Wage or Monthly Salary (26, 30, or calendar days) along with Fixed, 1x, 1.5x, or 2x OT rates.",
      support_g4:
        "In-App GitHub Updates: Direct APK users receive update notices inside Settings -> Check for Updates; Google Play Store builds receive updates directly through Google Play.",
      support_h2_ads: "2. Free Forever Model & Upcoming AdMob Plan",
      support_p_ads:
        "Lebar Book will never lock your attendance, overtime, or room split tools behind monthly subscriptions. Current initial builds (v1.0.x) run without active ads, and upcoming updates will introduce non-intrusive Google AdMob placements strictly in safe spaces so every feature stays 100% free:",
      support_ad_1:
        "Safe Banner Slots: Compact bottom banners outside active Attendance (P/HD/A), Calculator inputs, and QR camera screens so nothing shifts under your thumb.",
      support_ad_2:
        "Labeled Inline Cards: Clean native cards clearly marked as Sponsored inside secondary lists (never inside confirmation dialogs).",
      support_ad_3:
        "Post-Export Interstitial Only: Occasional full-screen ad only AFTER a Contractor PDF export or Monthly Report image save finishes — never on app startup or mid-entry.",
      support_ad_4:
        "Private Ledger Guarantee: Advertising partners only process standard AdMob device/ad identifiers (AD_ID) if enabled in those future updates and never access your wages, phone contacts, photos, room expenses, or Udhaar entries.",
      support_h2_links: "3. Official Legal & Project Links",
      privacy_kicker: "Legal & Google Play Data Safety",
      privacy_title: "Privacy Policy",
      privacy_intro:
        "Lebar Book (\"लेबर बुक\") is engineered as a 100% offline-first Android utility. Your attendance logs, salary rates, overtime calculations, proof photos, room expenses, shopping checklists, and Udhaar Khata records live strictly inside private local storage on your device.",
      privacy_h2_1: "1. On-Device Data Storage & Zero Ledger Selling",
      privacy_p1:
        "We do not require login accounts, do not run cloud databases, and never collect, upload, or sell your personal attendance, salary, overtime, room expenses, photos, contacts, or Udhaar records. Everything you write in the app remains strictly under your local device storage.",
      privacy_h2_ads: "2. Advertising Policy & Upcoming Google AdMob Disclosure",
      privacy_p_ads:
        "Initial builds (v1.0.x) ship without active ad SDKs. To keep Lebar Book permanently free with zero subscriptions, future updates will integrate Google AdMob in limited non-intrusive placements (bottom summary banners, labeled inline cards, and post-export interstitials — never blocking core hajiri taps). When AdMob is active in those updates:",
      privacy_ad_li1:
        "Technical Ad Telemetry Only: Google Mobile Ads SDK may automatically collect or process Device/Other IDs (Android Advertising ID / AD_ID), approximate IP-derived region, basic ad interaction events, and crash diagnostics strictly for ad delivery, frequency capping, and fraud prevention.",
      privacy_ad_li2:
        "Ledger Stays 100% Private: AdMob NEVER reads, uploads, or targets ads using your worker names, salary rates, attendance logs, room expenses, proof photos, or Udhaar Khata entries.",
      privacy_ad_li3:
        "Google Policies & Consent: Ad serving is governed by Google Privacy & Terms (policies.google.com/technologies/ads) and applicable regional consent prompts where required.",
      privacy_ad_li4:
        "Your Ad Choices: You can opt out of personalized ads or reset/delete your Advertising ID anytime via Android Settings -> Google -> Ads.",
      privacy_h2_2: "3. Exact Permissions & On-Device Usage",
      privacy_li_cam:
        "Camera (CAMERA): Used strictly when you capture site attendance proofs, bill images, or scan a roommate's offline QR code. Proof images are compressed and stamped locally.",
      privacy_li_bio:
        "Biometric (USE_BIOMETRIC): Used locally through Android's secure biometric prompt when you enable App Lock.",
      privacy_li_notif:
        "Notifications (POST_NOTIFICATIONS): Used strictly to trigger optional local offline reminders (default 8:00 PM) via Android AlarmManager.",
      privacy_li_net:
        "Internet (INTERNET): Used when checking api.github.com/repos/igjitendra/Lebar/releases/latest for app updates (and, in upcoming AdMob-enabled releases, loading non-blocking ads). Local Wi-Fi Room Sync works offline between devices on the same Wi-Fi or hotspot.",
      privacy_li_pkg:
        "Install Packages (REQUEST_INSTALL_PACKAGES): Present only in direct GitHub APK builds so you can install downloaded .apk updates cleanly; stripped from Google Play Store AAB distribution.",
      privacy_h2_3: "4. Backups, Sharing & Data Deletion",
      privacy_p3:
        "You hold complete control over your records. Export a full .zip backup (including database boxes and proof photos) anytime from Settings, share PDF/WhatsApp summaries explicitly, or clear app storage / uninstall to permanently erase all local data.",
      privacy_h2_4: "5. Children's Privacy & Contact",
      privacy_p4:
        "Lebar Book is built for working adults and contractors (18+). We do not knowingly collect personal data from children under 13. For privacy questions, support, or data requests, email Jitendra Kumar at contact@procsctools.in or visit lebarbook.procsctools.in/support.html.",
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
        "Because Lebar Book stores everything offline with zero cloud servers, losing or wiping your phone without exporting a .zip backup means records cannot be recovered remotely. Keep regular backups inside Google Drive or safe storage via Settings -> Backup.",
      terms_h2_ads: "4. Free App Model & Upcoming Ad-Supported Updates",
      terms_p_ads:
        "Lebar Book does not sell recurring subscriptions. Early builds operate ad-free while later updates will introduce non-intrusive Google AdMob placements (safe bottom banners, labeled native cards, and optional post-export interstitials) to sustain ongoing maintenance and free distribution. Core offline functionality remains available without network access.",
      terms_h2_4: "5. Support & Contact",
      terms_p4:
        "Questions, bug reports, or feedback? Contact Jitendra Kumar at contact@procsctools.in or visit lebarbook.procsctools.in/support.html.",
      err_title: "Page not found on Lebar Book",
      err_desc:
        "The page you requested does not exist or moved. Return to the main overview or open our Google Play Privacy Policy.",
      btn_go_home: "Back to Home",
    },
    hi: {
      brand_name: "लेबर बुक",
      nav_features: "फीचर्स",
      nav_screens: "स्क्रीनशॉट",
      nav_support: "सहायता (Support)",
      nav_privacy: "प्राइवेसी पॉलिसी",
      nav_terms: "नियम व शर्तें",
      hero_title: "हाजिरी, रूम खर्च और उधार खाता — बिना इंटरनेट के।",
      hero_lead:
        "रोज़ की हाजिरी, ओवरटाइम सैलरी, तारीख-समय वाली प्रूफ फोटो, रूममेट्स का हिसाब, खरीददारी चेकलिस्ट और उधार खाता सीधे फोन में रखें — हिंदी व English में।",
      btn_download_apk: "Android APK डाउनलोड करें (v1.0.10)",
      btn_view_screens: "स्क्रीनशॉट देखें",
      hero_meta: "100% फ्री · कोई सब्सक्रिप्शन नहीं · बिना इंटरनेट चले (Android 7.0+)",
      tab_home: "हाजिरी",
      tab_room: "रूम बुक",
      tab_udhaar: "उधार खाता",
      tab_reports: "रिपोर्ट",
      mod_title: "मज़दूरों और रूममेट्स के काम की हर चीज़",
      mod_sub:
        "1-टैप में रोज़ाना एंट्री और महीने के अंत में ठेकेदार व रूममेट्स के साथ पक्का हिसाब।",
      m1_badge: "लेबर बुक",
      m1_title: "हाजिरी, ओवरटाइम और फोटो प्रूफ",
      m1_desc:
        "1 टैप में P, HD, PH या A लगाएँ। दिहाड़ी या मासिक सैलरी, 1x/1.5x/2x OT रेट, खर्ची कटौती, ठेकेदार टीम मोड और तारीख-समय छपी प्रूफ फोटो सेव करें।",
      m2_badge: "रूम बुक",
      m2_title: "रूम का राशन, किराया और QR सिंक",
      m2_desc:
        "राशन, सब्ज़ी, गैस व किराया जोड़ें। गांव गए सदस्य को अनचेक करें, जानें किसे किसको रुपये देने हैं और QR या Wi-Fi से सबके फोन में सिंक करें।",
      m3_badge: "टूल्स टैब",
      m3_title: "उधार खाता और खरीददारी चेकलिस्ट",
      m3_desc:
        "किसको उधार दिया और कितना मिला — 1-टैप में चुकता करें व WhatsApp स्टेटमेंट भेजें। राशन-सामान चेकलिस्ट से खरीदा सामान सीधे रूम खर्चे में जोड़ें।",
      m4_badge: "रिपोर्ट व बैकअप",
      m4_title: "PDF रिपोर्ट, विजेट्स और .zip बैकअप",
      m4_desc:
        "12-सप्ताह हीटमैप और कमाई ग्राफ देखें, ठेकेदार को फोटो प्रूफ सहित PDF भेजें, होम स्क्रीन विजेट लगाएँ और फ़िंगरप्रिंट लॉक व .zip बैकअप रखें।",
      gal_title: "ऐप के असली स्क्रीनशॉट",
      gal_sub: "तेज़ धूप और कम रोशनी दोनों में साफ दिखने वाला डार्क इंटरफ़ेस।",
      gal_c1: "1-टैप हाजिरी व सैलरी",
      gal_c2: "कैलेंडर व एक साथ मार्क",
      gal_c3: "OT, एडवांस व प्रूफ",
      gal_c4: "रूम हिसाब व चुकता",
      gal_c5: "उधार खाता लेज़र",
      gal_c6: "खरीददारी चेकलिस्ट",
      gal_c7: "हीटमैप व PDF रिपोर्ट",
      gal_c8: "लॉक, विजेट व बैकअप",
      foot_copy:
        "Lebar Book (com.procsctools.lebarbook) · Jitendra Kumar · 100% फ्री, ऑफ़लाइन-फर्स्ट और बिना सब्सक्रिप्शन।",
      support_kicker: "सहायता केंद्र व डायरेक्ट सपोर्ट",
      support_title: "सहायता और संपर्क (Support)",
      support_intro:
        "क्या आपको हाजिरी-ओवरटाइम रेट, रूम बुक QR/Wi-Fi सिंक, .zip बैकअप रिस्टोर या Play Store जानकारी में मदद चाहिए? नीचे दिए ईमेल पर सीधे लिखें या गाइड पढ़ें।",
      support_card_title: "आधिकारिक सपोर्ट ईमेल",
      support_card_desc:
        "contact@procsctools.in पर ईमेल भेजते समय अपना ऐप वर्ज़न (Settings में देखें), फोन मॉडल और समस्या का छोटा विवरण या स्क्रीनशॉट जोड़ें। आमतौर पर 24 से 48 घंटे में जवाब मिलता है।",
      support_btn_email: "ईमेल भेजें: contact@procsctools.in",
      support_btn_copy: "ईमेल एड्रेस कॉपी करें",
      support_h2_guides: "1. त्वरित ऑफ़लाइन गाइड और समाधान",
      support_g1:
        "बैकअप और नया फोन ट्रांसफर: फोन बदलने या रीसेट करने से पहले रिपोर्ट -> सेटिंग्स -> बैकअप निकालें (.zip) से फाइल को Google Drive या सुरक्षित फोल्डर में सेव करें। फोटो सहित सारा डेटा बिना इंटरनेट रिस्टोर होता है।",
      support_g2:
        "रूम बुक QR स्कैन व Wi-Fi सिंक: सभी रूममेट्स को एक ही Wi-Fi या किसी एक के मोबाइल हॉटस्पॉट से जोड़ें, फिर Room Book -> QR / Live Sync से बिना इंटरनेट के खर्चा बराबर सिंक करें।",
      support_g3:
        "सैलरी और OT सेटअप: लेबर बुक के ऊपर बने रेट कार्ड पर टैप करके दिहाड़ी या मासिक (26, 30 या कैलेंडर दिन) सैलरी और Fixed, 1x, 1.5x या 2x OT रेट सेट करें।",
      support_g4:
        "ऐप अपडेट्स: GitHub APK यूज़र्स Settings -> Check for Updates से सीधे अपडेट जांच सकते हैं; Play Store बिल्ड Google Play के माध्यम से अपडेट होते हैं।",
      support_h2_ads: "2. फ्री-फॉरएवर मॉडल और आगामी AdMob विज्ञापन योजना",
      support_p_ads:
        "लेबर बुक कभी भी हाजिरी, सैलरी या रूम हिसाब पर मासिक सब्सक्रिप्शन (पेड लॉक) नहीं लगाएगा। शुरुआती वर्ज़न (v1.0.x) बिना विज्ञापन के चलते हैं, और आने वाले कुछ अपडेट्स के बाद ऐप को हमेशा फ्री रखने के लिए केवल सुरक्षित व हल्के Google AdMob विज्ञापन जोड़े जाएँगे:",
      support_ad_1:
        "सुरक्षित बैनर जगह: सक्रिय P/HD/A हाजिरी बटन, कैलकुलेटर या QR स्कैन स्क्रीन पर कभी कोई बैनर नहीं आएगा ताकि काम में रुकावट न हो।",
      support_ad_2:
        "स्पष्ट लेबल वाले नेटिव कार्ड: द्वितीयक लिस्ट में स्पष्ट 'Sponsored' लेबल के साथ साफ कार्ड।",
      support_ad_3:
        "सिर्फ एक्सपोर्ट के बाद इंटरस्टिशियल: ठेकेदार PDF रिपोर्ट या मासिक स्टेटमेंट सेव होने के बाद ही कभी-कभार विज्ञापन — ऐप खोलते समय या एंट्री के बीच कभी नहीं।",
      support_ad_4:
        "निजी हिसाब 100% सुरक्षित: आगामी अपडेट्स में AdMob सक्रिय होने पर भी आपकी सैलरी, हाजिरी, कॉन्टैक्ट्स, फोटो, रूम खर्च या उधार डेटा विज्ञापन नेटवर्क को कभी नहीं भेजा जाता।",
      support_h2_links: "3. कानूनी पेज और आधिकारिक लिंक",
      privacy_kicker: "कानूनी जानकारी व Google Play Data Safety",
      privacy_title: "प्राइवेसी पॉलिसी (Privacy Policy)",
      privacy_intro:
        "लेबर बुक (Lebar Book) पूरी तरह ऑफ़लाइन-फर्स्ट Android ऐप है। आपकी हाजिरी, सैलरी रेट, ओवरटाइम, फोटो प्रूफ, रूम खर्चे, चेकलिस्ट और उधार खाता डेटा सिर्फ आपके फोन के लोकल स्टोरेज में सुरक्षित रहता है।",
      privacy_h2_1: "1. फोन में ही डेटा स्टोरेज व शून्य निजी डेटा बिक्री",
      privacy_p1:
        "इस ऐप में कोई लॉगिन अकाउंट या क्लाउड सर्वर नहीं है। हम आपकी व्यक्तिगत हाजिरी, पगार, रूम खर्च, फोटो, फोन नंबर या उधार रिकॉर्ड कभी इकट्ठा, सर्वर पर अपलोड या किसी को बेचते नहीं हैं।",
      privacy_h2_ads: "2. विज्ञापन नीति व आगामी Google AdMob जानकारी",
      privacy_p_ads:
        "शुरुआती वर्ज़न (v1.0.x) बिना किसी विज्ञापन SDK के आते हैं। बिना सब्सक्रिप्शन ऐप को हमेशा फ्री रखने के लिए आगामी अपडेट्स में सुरक्षित जगहों पर हल्के Google AdMob विज्ञापन (नीचे का बैनर, लेबल नेटिव कार्ड और PDF एक्सपोर्ट के बाद इंटरस्टिशियल) जोड़े जाएँगे। जब आने वाले अपडेट्स में AdMob चालू होगा:",
      privacy_ad_li1:
        "केवल तकनीकी एड डेटा: Google Mobile Ads SDK विज्ञापन दिखाने, फ्रीक्वेंसी सीमित करने और फ्रॉड रोकने के लिए Device/Other IDs (Android Advertising ID / AD_ID), अनुमानित क्षेत्र, विज्ञापन इंटरैक्शन और क्रैश लॉग प्रोसेस कर सकता है।",
      privacy_ad_li2:
        "आपका हिसाब 100% प्राइवेट रहेगा: AdMob आपकी हाजिरी, सैलरी, रूम खर्च, फोटो प्रूफ, उधार रिकॉर्ड या नाम को कभी पढ़ या इस्तेमाल नहीं कर सकता।",
      privacy_ad_li3:
        "Google पॉलिसी व सहमति: विज्ञापन Google Privacy & Terms (policies.google.com/technologies/ads) और लागू क्षेत्रीय सहमति नियमों के तहत दिखेंगे।",
      privacy_ad_li4:
        "यूज़र नियंत्रण: आप Android Settings -> Google -> Ads में जाकर कभी भी Personalized Ads बंद कर सकते हैं या Advertising ID रीसेट/डिलीट कर सकते हैं।",
      privacy_h2_2: "3. अनुमतियों का सटीक उपयोग",
      privacy_li_cam:
        "कैमरा (CAMERA): केवल तब उपयोग होता है जब आप काम की प्रूफ फोटो, बिल फोटो या Room Book QR कोड स्कैन करते हैं।",
      privacy_li_bio:
        "बायोमेट्रिक (USE_BIOMETRIC): आपके द्वारा ऐप लॉक चालू करने पर फोन के फ़िंगरप्रिंट सिस्टम से लॉक खोलने के लिए।",
      privacy_li_notif:
        "नोटिफिकेशन (POST_NOTIFICATIONS): फोन में ऑफ़लाइन चलने वाले शाम 8 बजे के हाजिरी रिमाइंडर के लिए।",
      privacy_li_net:
        "इंटरनेट (INTERNET): केवल GitHub पर नया वर्ज़न अपडेट जांचने (और आने वाले AdMob अपडेट्स में विज्ञापन लोड करने) के लिए। रूम बुक Wi-Fi सिंक बिना इंटरनेट के एक ही Wi-Fi/Hotspot वाले फोनों के बीच होता है।",
      privacy_li_pkg:
        "पैकेज इंस्टॉल (REQUEST_INSTALL_PACKAGES): केवल GitHub APK यूज़र्स को इन-ऐप अपडेट इंस्टॉल करने के लिए; Play Store AAB बिल्ड में इसकी आवश्यकता नहीं होती।",
      privacy_h2_3: "4. बैकअप, शेयरिंग और डेटा डिलीट",
      privacy_p3:
        "आपके डेटा पर 100% नियंत्रण आपका है। सेटिंग्स से कभी भी पूरा .zip बैकअप निकालें, अपनी मर्ज़ी से WhatsApp/PDF भेजें, या ऐप का डेटा क्लियर / अनइंस्टॉल करके सारा रिकॉर्ड हमेशा के लिए हटा दें।",
      privacy_h2_4: "5. बच्चों की प्राइवेसी और संपर्क",
      privacy_p4:
        "यह ऐप वयस्क कामगारों और ठेकेदारों (18+) के लिए है; हम जानबूझकर 13 वर्ष से कम बच्चों का डेटा एकत्र नहीं करते। किसी भी सवाल या सहायता के लिए Jitendra Kumar से contact@procsctools.in पर ईमेल करें या lebarbook.procsctools.in/support.html पर जाएँ।",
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
      terms_h2_ads: "4. फ्री ऐप मॉडल व आगामी विज्ञापन-समर्थित अपडेट",
      terms_p_ads:
        "Lebar Book में कोई मासिक सब्सक्रिप्शन नहीं बेचा जाता। शुरुआती वर्ज़न विज्ञापन-मुक्त हैं और ऐप को हमेशा फ्री व अपडेटेड रखने के लिए बाद के अपडेट्स में हल्के, गैर-दखलअंदाज़ी वाले Google AdMob विज्ञापन जोड़े जा सकते हैं। मुख्य ऑफ़लाइन सुविधाएँ बिना इंटरनेट भी हमेशा चलेंगी।",
      terms_h2_4: "5. सहायता और संपर्क",
      terms_p4:
        "सहायता, समस्या रिपोर्ट या सुझाव के लिए ईमेल करें: contact@procsctools.in या देखें lebarbook.procsctools.in/support.html",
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

  function initCopyButtons() {
    document.querySelectorAll(".copy-btn[data-copy]").forEach((btn) => {
      btn.addEventListener("click", async () => {
        const value = btn.getAttribute("data-copy");
        const feedbackId = btn.getAttribute("data-feedback-id");
        const feedbackEl = feedbackId ? document.getElementById(feedbackId) : null;
        if (!value) return;

        let copied = false;
        try {
          if (navigator.clipboard && navigator.clipboard.writeText) {
            await navigator.clipboard.writeText(value);
            copied = true;
          }
        } catch (_) {}

        if (!copied) {
          try {
            const ta = document.createElement("textarea");
            ta.value = value;
            ta.setAttribute("readonly", "");
            ta.style.position = "fixed";
            ta.style.opacity = "0";
            document.body.appendChild(ta);
            ta.select();
            copied = document.execCommand("copy");
            document.body.removeChild(ta);
          } catch (_) {}
        }

        if (feedbackEl) {
          const isHi = document.documentElement.lang === "hi";
          feedbackEl.textContent = copied
            ? isHi
              ? "कॉपी हो गया: " + value
              : "Copied to clipboard: " + value
            : value;
        }
      });
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    initLang();
    initScreenSwitcher();
    initMobileMenu();
    initCopyButtons();
  });
})();
