(function () {
  "use strict";

  const PLAY_STORE_URL =
    "https://play.google.com/store/apps/details?id=com.procsctools.lebarbook";

  const INVITE_MESSAGES = {
    en: {
      general:
        "Track daily attendance, overtime salary, timestamped photo proofs, room expenses, shopping checklists, budget & udhaar — 100% offline and subscription-free with Lebar Book!\n\nDownload free on Google Play:\n" +
        PLAY_STORE_URL,
      roommate:
        "Let's manage our room ration, milk, gas & rent expenses cleanly on Lebar Book! Split costs fairly, exclude anyone away at home, and sync across phones via QR scan without internet.\n\nDownload free on Google Play:\n" +
        PLAY_STORE_URL,
      contractor:
        "Manage multiple workers' daily attendance, overtime, cash advances, and timestamped site photo proof PDFs in one offline app — Lebar Book!\n\nDownload free on Google Play:\n" +
        PLAY_STORE_URL,
    },
    hi: {
      general:
        "रोज़ की हाजिरी, कंपनी/दिहाड़ी सैलरी, ओवरटाइम, तारीख-समय छपी फोटो प्रूफ, रूम राशन हिसाब, चेकलिस्ट, बजट और उधार खाता — सब 100% फ्री व बिना इंटरनेट के Lebar Book में रखें!\n\nGoogle Play Store से डाउनलोड करें:\n" +
        PLAY_STORE_URL,
      roommate:
        "रूम के राशन, दूध, सब्जी, गैस और किराए का पक्का हिसाब अब Lebar Book पर रखें! गांव जाने पर टिक हटाएं और सिर्फ QR स्कैन करके सबके फोन में बराबर हिसाब देखें।\n\nGoogle Play Store से डाउनलोड करें:\n" +
        PLAY_STORE_URL,
      contractor:
        "साइट के सभी मिस्त्री व मजदूरों की हाजिरी, खर्ची, ओवरटाइम और प्रूफ फोटो सहित PDF रिपोर्ट एक ही ऑफ़लाइन ऐप Lebar Book में संभालें — बिना किसी सब्सक्रिप्शन के!\n\nGoogle Play Store से डाउनलोड करें:\n" +
        PLAY_STORE_URL,
    },
  };

  const I18N = {
    en: {
      brand_name: "Lebar Book",
      nav_features: "Features",
      nav_screens: "Screenshots",
      nav_share: "Share App",
      nav_support: "Support",
      nav_privacy: "Privacy Policy",
      nav_terms: "Terms",
      nav_guides: "Guides",
      guides_title: "Free Guides for Workers & Roommates",
      guides_sub: "54 plain-language guides in Hindi and English — attendance, salary maths, overtime, kharchi, room expenses, udhaar and backups.",
      gl1: "Working out a full month's salary, step by step",
      gl2: "How to find your overtime rate from your salary",
      gl3: "26, 30 or calendar days: how salary is divided",
      gl4: "Splitting room expenses fairly",
      gl5: "Salary dispute with your contractor? Steps that work",
      gl6: "Backup and restore: don't lose your records",
      btn_all_guides: "Browse all guides",
      faq_a5: "Yes. Workers in the Gulf, Nepal, Bangladesh, Malaysia, Singapore and elsewhere can choose their language (8 available, including Arabic, Urdu, Bengali and Nepali) and their currency in Settings. Only the currency symbol changes — amounts are never converted.",
      faq_q5: "Can I use Lebar Book outside India?",
      wn5_d: "हिंदी, English, বাংলা, नेपाली, اردو, العربية, മലയാളം, தமிழ். Pick your currency too — AED, SAR, QAR, KWD, NPR, BDT, MYR and more.",
      wn5_t: "8 Languages & Your Currency",
      nav_new: "What's New",
      new_pill: "New in v1.0.24: 8 languages & your own currency",
      chip1: "100% Free",
      chip2: "Works Offline",
      chip3: "No Login",
      chip4: "8 Languages",
      fc1_l: "Still Pending",
      fc2_l: "Overtime today",
      fc2_v: "2 h = ₹200",
      fc3_l: "Match result",
      fc3_v: "27 days match ✓",
      st1: "Offline — no internet needed",
      st2: "No subscription, no ads today",
      st3: "Languages, incl. Arabic & Urdu",
      st4: "Free guides on salary & OT",
      wn_badge: "What's new · v1.0.24",
      wn_title: "New tools that end payday arguments — now in 8 languages",
      wn_sub: "Built from what workers and contractors asked for most.",
      wn1_t: "Salary Account",
      wn1_d: "Record every payment against the right month. Pending amounts carry forward, so \"how much is still left?\" has one clear answer.",
      wn2_t: "Voice Entry",
      wn2_d: "Say \"aaj haazir, 2 ghante overtime, 500 kharchi\". Check it, tap save. Hindi, Hinglish or English.",
      wn3_t: "Attendance Match (QR)",
      wn3_d: "Worker and contractor scan once. Only the days that differ show up — no more checking 30 days by hand.",
      wn4_t: "Backup Password & Reminder",
      wn4_d: "Lock your .zip backup with a password, and get a gentle reminder when it's been a week since your last backup.",
      wn_more: "Read the guide →",
      how_title: "How it works",
      how_sub: "Three steps. Less than a minute a day.",
      how1_t: "Set your rate once",
      how1_d: "Daily wage or monthly salary, OT rate, shift hours, paid Sundays. Takes five minutes.",
      how2_t: "Mark each day in one tap",
      how2_d: "Present, half day, OT, kharchi — from the app, the home-screen widget or by voice. Add a photo when it matters.",
      how3_t: "Settle payday calmly",
      how3_d: "Share a PDF or WhatsApp card, match with your contractor, and record what you were paid.",
      fin_title: "Your hisaab, on your phone. Not in someone else's register.",
      fin_sub: "Free on Google Play. Works without internet. Your data stays on your phone.",
      hero_title: "Work ledger, room splits, and budget — completely offline.",
      hero_lead:
        "Built for factory workers, construction staff, contractors, and roommates. Track attendance, 28–31d company overtime, timestamped proof photos, shared room bills, udhaar, and monthly budgets in Hindi or English.",
      btn_play_store: "Get it on Google Play",
      btn_share_hero: "Share with Friends",
      btn_view_screens: "Screenshots",
      hero_meta:
        "v1.0.24 · Free & Ad-Free Today · Zero Subscriptions · 100% Offline (Android 7.0+)",
      hero_alt_link: "Also available: Signed APK & Releases on GitHub",
      tab_home: "Hajiri",
      tab_calendar: "Calendar",
      tab_room: "Room Book",
      tab_udhaar: "Udhaar",
      tab_reports: "Reports",
      mod_title: "Everything workers & roommates need",
      mod_sub:
        "One fast offline register built to stop end-of-month payroll disputes and roommate bill confusion.",
      m1_badge: "Lebar Book",
      m1_title: "Hajiri, Company Payroll, OT & Proof",
      m1_desc:
        "One-tap Present, Half Day, Paid Holiday, and Absent marking on a color-coded calendar with contractor team support.",
      m1_li1: "Daily Wage & Company Monthly modes (28–31 calendar days, 26d, or 30d)",
      m1_li2: "Fixed ₹/hr plus 1x, 1.5x & 2x OT + Paid Sunday Off calculation",
      m1_li3: "Camera/gallery photos automatically stamped with date & time",
      m1_li4: "Bulk Mark missed days + multi-worker Contractor Team payroll",
      m2_badge: "Room Book",
      m2_title: "Shared Ration, Rent & QR Wi-Fi Sync",
      m2_desc:
        "Track ration, vegetables, milk, gas, electricity, and rent together without cloud logins or internet servers.",
      m2_li1: "Exclude absent/away roommates per expense & attach bill photos",
      m2_li2: "Minimal-transfer settlement (Who pays whom) + Paid & Undo",
      m2_li3: "Edit/delete members, manage multiple rooms & archive monthly history",
      m2_li4: "Instant 2-phone merge via QR Scan + local Wi-Fi / Hotspot sync",
      m3_badge: "Tools Hub",
      m3_title: "Udhaar Khata, Checklist & Budget Planner",
      m3_desc:
        "Three everyday financial tools inside one fast hub with instant Hindi & English WhatsApp card sharing.",
      m3_li1: "Udhaar Khata: person-wise given/received ledger & 1-tap Settle",
      m3_li2: "Shopping Checklist: quick chips & 1-tap send directly to Room Book",
      m3_li3: "Personal Budget: auto-syncs Lebar work pay & your Room expense share",
      m3_li4: "Budget gauge ring, Daily Safe Spend, Fixed Bills & Savings Goals",
      m4_badge: "Reports & Vault",
      m4_title: "Heatmaps, PDF Reports, Widgets & ZIP",
      m4_desc:
        "Turn your daily logs into contractor-proof statements while protecting your privacy on-device.",
      m4_li1: "12-week consistency heatmap & 1M/3M/6M/1Y earnings vs spend chart",
      m4_li2: "A4 Contractor PDF reports embedding all timestamped proof photos",
      m4_li3: "Home Screen widgets (1-tap P/HD/+1h OT) & app-icon quick shortcuts",
      m4_li4: "Fingerprint/PIN lock, 8 PM offline reminder & full .zip backup",
      gal_title: "App Screenshots",
      gal_sub: "Real mobile screens built for bright worksites and night rooms alike.",
      gal_c1: "1-Tap Hajiri & Salary",
      gal_c2: "Calendar & Bulk Mark",
      gal_c3: "OT, Advance & Proof",
      gal_c4: "Room Split & Settle",
      gal_c5: "Udhaar Khata Ledger",
      gal_c6: "Shopping Checklist",
      gal_c7: "Heatmap & PDF Reports",
      gal_c8: "Lock, Widgets & Backup",
      share_badge: "Grow Together · Share Free App",
      share_title: "Share Lebar Book with Co-Workers & Roommates",
      share_desc:
        "Room Book QR Sync works best when every roommate has Lebar Book installed, and workers save real money when contractors accept photo-proof PDFs. Send the official Play Store link in 1 tap.",
      role_general: "For Co-Workers",
      role_roommate: "For Roommates",
      role_contractor: "For Contractors",
      btn_share_whatsapp: "Share on WhatsApp",
      btn_native_share: "Share via...",
      btn_copy_play: "Copy Play Store Link",
      faq_title: "Common Questions",
      faq_sub: "Clear answers about offline reliability, backups, and our zero-subscription promise.",
      faq_q1: "Does Lebar Book really work without mobile internet?",
      faq_a1:
        "Yes. Marking attendance, OT, camera timestamp proofs, Room Book splits, Udhaar, Budget Planner, PDF generation, and .zip backups work 100% offline. Roommates can even sync phones over a shared hotspot without internet.",
      faq_q2: "Is there any monthly subscription or hidden fee?",
      faq_a2:
        "No. Every module — Contractor Team mode, photo PDFs, Budget Planner, Widgets, and .zip backups — is unlocked with zero subscriptions. Current versions also have zero ads.",
      faq_q3: "What happens if I change or reset my phone?",
      faq_a3:
        "Because data never touches cloud servers, open Settings -> Export Full Backup (.zip) to save your registers and all proof/bill photos to Google Drive or WhatsApp before switching phones, then restore offline.",
      faq_q4: "Will future updates add ads?",
      faq_a4:
        "Early releases stay completely ad-free. If non-intrusive ads are introduced in a much later update to cover maintenance, all ledgers remain free without subscriptions and Play Data Safety will be updated beforehand.",
      foot_copy:
        "Lebar Book (com.procsctools.lebarbook) · Built by Jitendra Kumar · Free, Offline-First & Zero Subscriptions.",
      support_kicker: "Help Center & Direct Support",
      support_title: "Support & Contact",
      support_intro:
        "Need help with company salary modes, Room Book QR/Hotspot sync, Budget Planner, .zip backup restore, or Play Store updates? Write to us directly or check the quick guides below.",
      support_card_title: "Official Support Desk",
      support_card_desc:
        "Write to contact@procsctools.in with your app version (found in Settings), phone model, and a short description or screenshot. Typical response window is 24 to 48 hours.",
      support_btn_email: "Email contact@procsctools.in",
      support_btn_copy: "Copy Email Address",
      support_h2_guides: "1. Quick Offline Guides & Troubleshooting",
      support_g1:
        "Backup & Phone Transfer: Open Reports -> Settings -> Export Full Backup (.zip) and save the file to Google Drive or personal WhatsApp before changing phones. All proof and bill photos restore offline.",
      support_g2:
        "Room Book QR Scan & Wi-Fi Sync: Connect roommates to one Wi-Fi router or a phone's hotspot, then use Room Book -> Sync / QR to merge expenses, edits, and deletions without internet.",
      support_g3:
        "Company Salary, Paid Sunday & OT: Tap your salary card to pick Monthly Salary, choose 28–31 Calendar Days (or 26d/30d), select 1x/1.5x/2x OT multipliers, and enable Paid Sunday Off.",
      support_g4:
        "Personal Budget, Checklist & Widgets: Use Tools -> Checklist to send bought groceries directly into Room Book, track daily safe spend in Budget Planner, and pin Home Screen widgets from Settings.",
      support_h2_ads: "2. 100% Free Utility — Zero Subscriptions",
      support_p_ads:
        "Lebar Book will never lock your attendance, overtime, PDF export, or room split tools behind paid plans or monthly subscriptions. The current Google Play release runs completely ad-free and offline-first; if any future version introduces optional ad-supported sustainability, full disclosures and Play Data Safety updates will be published in advance.",
      support_h2_links: "3. Official Google Play & Legal Links",
      privacy_kicker: "Legal & Google Play Data Safety",
      privacy_title: "Privacy Policy",
      privacy_intro:
        "Lebar Book (\"लेबर बुक\") is engineered as a 100% offline-first Android utility. Your attendance logs, salary rates, overtime calculations, proof photos, room expenses, checklists, budget plans, and Udhaar Khata records live strictly inside private local storage on your device.",
      privacy_h2_1: "1. On-Device Data Storage & Zero Ledger Selling",
      privacy_p1:
        "We do not require login accounts, do not run cloud databases, and never collect, upload, or sell your personal attendance, salary, overtime, room expenses, photos, contacts, or Udhaar records. Everything you write in the app remains strictly under your local device storage.",
      privacy_h2_ads: "2. Zero Ads & Zero Tracking in Current Releases",
      privacy_p_ads:
        "The current release of Lebar Book contains zero third-party advertising SDKs, zero ad networks, and zero analytics trackers. If optional, non-intrusive ad support is ever added in a future update to keep the app subscription-free, this Privacy Policy and our Google Play Data Safety disclosures will be updated before that release ships — and your personal attendance, wages, room expenses, photos, and udhaar notes will always stay private on your device.",
      privacy_h2_2: "3. Exact Permissions & On-Device Usage",
      privacy_li_cam:
        "Camera (CAMERA): Used strictly when you capture site attendance proofs, bill images, or scan a roommate's offline QR code. Proof images are compressed and stamped locally.",
      privacy_li_voice:
        "Voice Entry (optional): When you tap the mic, Android's built-in speech service (Google) turns your words into text. Lebar Book does not record or store audio and needs no microphone permission; only the recognised text is used on-device to fill today's entry.",
      privacy_li_bio:
        "Biometric (USE_BIOMETRIC): Used locally through Android's secure biometric prompt when you enable App Lock (including screen-capture protection).",
      privacy_li_notif:
        "Notifications (POST_NOTIFICATIONS): Used strictly to trigger optional local offline reminders (default 8:00 PM) via Android AlarmManager.",
      privacy_li_net:
        "Internet (INTERNET): Used solely for Google Play In-App Updates / Review flows and opening support or policy links when tapped. Room Book QR and Wi-Fi sync run locally between devices on your shared Wi-Fi/hotspot without cloud servers.",
      privacy_h2_3: "4. Backups, Sharing & Data Deletion",
      privacy_p3:
        "You hold complete control over your records. Export a full .zip backup (including database boxes and proof photos) anytime from Settings, share PDF/WhatsApp summaries or invite friends explicitly, or clear app storage / uninstall to permanently erase all local data.",
      privacy_h2_4: "5. Children's Privacy & Contact",
      privacy_p4:
        "Lebar Book is built for working adults and contractors (18+). We do not knowingly collect personal data from children under 13. For privacy questions, support, or data requests, email Jitendra Kumar at contact@procsctools.in or visit lebarbook.procsctools.in/support.html.",
      terms_kicker: "Software Usage & Disclaimer",
      terms_title: "Terms of Use",
      terms_intro:
        "By downloading or using Lebar Book (com.procsctools.lebarbook), you agree to these straightforward offline utility terms.",
      terms_h2_1: "1. Personal Ledger & Calculator Tool",
      terms_p1:
        "Lebar Book helps workers, contractors, and roommates track attendance, overtime, split expenses, personal budgets, and udhaar balances locally. Calculations follow formulas you configure (Daily/Monthly rate, OT multiplier, and split selections). Always verify totals against site registers before final payroll or cash settlements.",
      terms_h2_2: "2. Personal Offline Ledger Only",
      terms_p2:
        "This app does not process digital payments, transfer funds, hold money, or act as a certified accounting or tax platform. Marked 'Paid' entries and Udhaar notes are personal offline reminders only.",
      terms_h2_3: "3. Local Data & Backup Responsibility",
      terms_p3:
        "Because Lebar Book stores everything offline with zero cloud servers, losing or wiping your phone without exporting a .zip backup means records cannot be recovered remotely. Keep regular backups inside Google Drive or safe storage via Settings -> Backup.",
      terms_h2_ads: "4. Free App Model & Updates",
      terms_p_ads:
        "Lebar Book does not sell recurring subscriptions. Current Google Play releases run ad-free and offline-first. Any future update adding optional ads to sustain free maintenance will be disclosed in advance in our Privacy Policy and Play Store listing.",
      terms_h2_4: "5. Support & Contact",
      terms_p4:
        "Questions, bug reports, or feedback? Contact Jitendra Kumar at contact@procsctools.in or visit lebarbook.procsctools.in/support.html.",
      err_title: "Page not found on Lebar Book",
      err_desc:
        "The page you requested does not exist or moved. Return to the main overview or open Google Play Store.",
      btn_go_home: "Back to Home",
    },
    hi: {
      brand_name: "लेबर बुक",
      nav_features: "फीचर्स",
      nav_screens: "स्क्रीनशॉट",
      nav_share: "ऐप शेयर करें",
      nav_support: "सहायता (Support)",
      nav_privacy: "प्राइवेसी पॉलिसी",
      nav_terms: "नियम व शर्तें",
      nav_guides: "गाइड",
      guides_title: "मज़दूरों और रूममेट्स के लिए फ्री गाइड",
      guides_sub: "हिंदी और English में 54 आसान गाइड — हाजिरी, पगार का हिसाब, ओवरटाइम, खर्ची, रूम खर्च, उधार और बैकअप।",
      gl1: "पूरे महीने की पगार कैसे निकालें, स्टेप बाय स्टेप",
      gl2: "अपनी सैलरी से ओवरटाइम रेट कैसे निकालें",
      gl3: "26, 30 या महीने के दिन: सैलरी का भाग कैसे लगता है",
      gl4: "रूम का खर्चा बराबर बाँटना",
      gl5: "ठेकेदार से पगार का विवाद? ऐसे कदम जो काम करते हैं",
      gl6: "बैकअप और रिस्टोर: अपना रिकॉर्ड मत खोइए",
      btn_all_guides: "सभी गाइड देखें",
      faq_a5: "हाँ। खाड़ी देश, नेपाल, बांग्लादेश, मलेशिया, सिंगापुर या कहीं भी काम करने वाले सेटिंग्स में अपनी भाषा (अरबी, उर्दू, बांग्ला, नेपाली समेत 8) और अपनी करेंसी चुन सकते हैं। सिर्फ़ करेंसी का चिन्ह बदलता है — रकम कभी convert नहीं होती।",
      faq_q5: "क्या लेबर बुक भारत के बाहर चल सकता है?",
      wn5_d: "हिंदी, English, বাংলা, नेपाली, اردو, العربية, മലയാളം, தமிழ். अपनी करेंसी भी चुनें — AED, SAR, QAR, KWD, NPR, BDT, MYR और भी।",
      wn5_t: "8 भाषाएँ और अपनी करेंसी",
      nav_new: "नया क्या है",
      new_pill: "v1.0.24 में नया: 8 भाषाएँ और अपनी करेंसी",
      chip1: "100% फ्री",
      chip2: "बिना इंटरनेट",
      chip3: "कोई लॉगिन नहीं",
      chip4: "8 भाषाएँ",
      fc1_l: "अभी बाकी",
      fc2_l: "आज का ओवरटाइम",
      fc2_v: "2 घं = ₹200",
      fc3_l: "मिलान का नतीजा",
      fc3_v: "27 दिन मिले ✓",
      st1: "ऑफ़लाइन — इंटरनेट की ज़रूरत नहीं",
      st2: "कोई सब्सक्रिप्शन नहीं, अभी कोई ऐड नहीं",
      st3: "भाषाएँ, अरबी और उर्दू समेत",
      st4: "पगार और OT पर फ्री गाइड",
      wn_badge: "नया क्या है · v1.0.24",
      wn_title: "पगार के दिन का झगड़ा ख़त्म करने वाले टूल — अब 8 भाषाओं में",
      wn_sub: "मज़दूरों और ठेकेदारों ने जो सबसे ज़्यादा माँगा, वही बनाया।",
      wn1_t: "पगार का हिसाब",
      wn1_d: "हर भुगतान सही महीने में दर्ज कीजिए। बाकी रकम आगे चलती है, तो \"अभी कितना बाकी है?\" का एक साफ़ जवाब मिलता है।",
      wn2_t: "बोलकर एंट्री",
      wn2_d: "बोलिए \"आज हाजिर, 2 घंटे ओवरटाइम, 500 खर्ची\"। देखिए, सेव दबाइए। हिंदी, Hinglish या English।",
      wn3_t: "हाजिरी मिलान (QR)",
      wn3_d: "मज़दूर और ठेकेदार एक बार स्कैन करें। सिर्फ़ अलग वाले दिन दिखते हैं — 30 दिन हाथ से मिलाने की ज़रूरत नहीं।",
      wn4_t: "बैकअप पासवर्ड और रिमाइंडर",
      wn4_d: ".zip बैकअप पर पासवर्ड लगाइए, और पिछले बैकअप को हफ़्ता होने पर हल्का-सा रिमाइंडर पाइए।",
      wn_more: "गाइड पढ़ें →",
      how_title: "कैसे काम करता है",
      how_sub: "तीन कदम। रोज़ एक मिनट से भी कम।",
      how1_t: "एक बार रेट सेट कीजिए",
      how1_d: "दिहाड़ी या मंथली सैलरी, OT रेट, शिफ्ट के घंटे, पेड रविवार। पाँच मिनट का काम।",
      how2_t: "हर दिन एक टैप में",
      how2_d: "हाजिर, आधा दिन, OT, खर्ची — ऐप से, होम स्क्रीन विजेट से या बोलकर। ज़रूरत हो तो फोटो जोड़िए।",
      how3_t: "पगार का दिन शांति से",
      how3_d: "PDF या WhatsApp कार्ड भेजिए, ठेकेदार से मिलान कीजिए, और जो पैसा मिला वो दर्ज कीजिए।",
      fin_title: "आपका हिसाब, आपके फ़ोन में। किसी और के रजिस्टर में नहीं।",
      fin_sub: "Google Play पर फ्री। बिना इंटरनेट चलता है। आपका डेटा आपके फ़ोन में ही रहता है।",
      hero_title: "हाजिरी, ओवरटाइम, रूम खर्च और बजट — 100% ऑफ़लाइन।",
      hero_lead:
        "फैक्ट्री वर्कर, कंस्ट्रक्शन लेबर, ठेकेदारों और रूममेट्स के लिए बनाया गया देसी डिजिटल रजिस्टर। दिहाड़ी व कंपनी सैलरी, टाइमस्टैम्प फोटो प्रूफ, रूम स्प्लिट, उधार खाता और बजट प्लानर अब हिंदी व English में।",
      btn_play_store: "Google Play से डाउनलोड करें",
      btn_share_hero: "मित्रों को शेयर करें",
      btn_view_screens: "स्क्रीनशॉट देखें",
      hero_meta:
        "v1.0.24 · पूरी तरह फ्री व विज्ञापन-मुक्त · कोई सब्सक्रिप्शन नहीं · बिना इंटरनेट चले",
      hero_alt_link: "वैकल्पिक: GitHub Releases पर साइन किया हुआ APK भी उपलब्ध",
      tab_home: "हाजिरी",
      tab_calendar: "कैलेंडर",
      tab_room: "रूम बुक",
      tab_udhaar: "उधार खाता",
      tab_reports: "रिपोर्ट",
      mod_title: "मज़दूरों, ठेकेदारों और रूममेट्स के काम की हर चीज़",
      mod_sub:
        "रोज़ 1-टैप में एंट्री और महीने के अंत में बिना किसी बहस के पाई-पाई का पक्का हिसाब।",
      m1_badge: "लेबर बुक",
      m1_title: "हाजिरी, कंपनी सैलरी, OT व प्रूफ",
      m1_desc:
        "1 टैप में P, HD, PH या A लगाएँ — ठेकेदार टीम मोड और कस्टम डे-रेट के साथ।",
      m1_li1: "दिहाड़ी और कंपनी मासिक सैलरी (28–31 दिन, 26 दिन या 30 दिन नियम)",
      m1_li2: "फिक्स ₹/घंटा या 1x, 1.5x, 2x OT + रविवार पेड छुट्टी (Paid Sunday)",
      m1_li3: "काम या रजिस्टर फोटो पर अपने आप तारीख व समय (Timestamp) छपना",
      m1_li4: "छूटी तारीखों के लिए बल्क मार्क + 5–30 मजदूरों की ठेकेदार टीम बुक",
      m2_badge: "रूम बुक",
      m2_title: "राशन, किराया और QR Wi-Fi सिंक",
      m2_desc:
        "कमरे का राशन, सब्ज़ी, दूध, गैस, बिजली व किराया बिना किसी इंटरनेट सर्वर के संभालें।",
      m2_li1: "गाँव/बाहर गए रूममेट को स्प्लिट से अनचेक करें व बिल फोटो जोड़ें",
      m2_li2: "सटीक हिसाब ('किसे किसको कितने ₹ देने हैं') + Paid चुकता और Undo",
      m2_li3: "रूममेट एडिट/डिलीट, मल्टीपल रूम व महीना क्लोज़ आर्काइव हिस्ट्री",
      m2_li4: "बिना इंटरनेट QR स्कैन व लोकल Wi-Fi/Hotspot से सबके फोन में सिंक",
      m3_badge: "टूल्स टैब",
      m3_title: "उधार खाता, चेकलिस्ट और बजट प्लानर",
      m3_desc:
        "पैसों के लेन-देन, सामान की लिस्ट और मासिक बचत के तीन स्मार्ट टूल्स एक साथ।",
      m3_li1: "उधार खाता: किससे लेना / किसको देना + व्यक्ति-वार खाता व WhatsApp",
      m3_li2: "खरीददारी चेकलिस्ट: 1 क्लिक में खरीदा सामान सीधे रूम बुक में भेजें",
      m3_li3: "बजट प्लानर: लेबर बुक कमाई और रूम बुक आपका हिस्सा अपने आप सिंक",
      m3_li4: "बजट रिंग, रोज़ सुरक्षित खर्च, निश्चित मासिक बिल व बचत लक्ष्य",
      m4_badge: "रिपोर्ट व सुरक्षा",
      m4_title: "हीटमैप, PDF रिपोर्ट, विजेट्स व .zip बैकअप",
      m4_desc:
        "पूरे साल का कामकाज साफ़ ग्राफ में देखें और अपना डेटा सुरक्षित फोन में लॉक रखें।",
      m4_li1: "12-सप्ताह स्ट्रीक हीटमैप और 1 माह/3 माह/6 माह/1 साल कमाई-खर्च ग्राफ",
      m4_li2: "ठेकेदार के लिए फोटो प्रूफ सहित साफ A4 PDF व WhatsApp इमेज कार्ड",
      m4_li3: "होम स्क्रीन विजेट (बाहर से 1-टैप P/HD/+1h OT) व ऐप शॉर्टकट्स",
      m4_li4: "फिंगरप्रिंट/PIN लॉक, शाम 8 बजे अलर्ट और फोटो सहित .zip बैकअप",
      gal_title: "ऐप के असली स्क्रीनशॉट",
      gal_sub: "तेज़ धूप व कम रोशनी दोनों में साफ़ दिखने वाला भरोसेमंद इंटरफ़ेस।",
      gal_c1: "1-टैप हाजिरी व सैलरी",
      gal_c2: "कैलेंडर व बल्क मार्क",
      gal_c3: "OT, खर्ची व फोटो प्रूफ",
      gal_c4: "रूम हिसाब व चुकता",
      gal_c5: "उधार खाता लेज़र",
      gal_c6: "खरीददारी चेकलिस्ट",
      gal_c7: "हीटमैप व PDF रिपोर्ट",
      gal_c8: "लॉक, विजेट व बैकअप",
      share_badge: "साथ बढ़ें · फ्री ऐप शेयर करें",
      share_title: "मित्रों, साथियों और रूममेट्स को ऐप शेयर करें",
      share_desc:
        "रूम बुक QR सिंक तभी मज़ेदार चलता है जब कमरे के सभी लोगों के फोन में Lebar Book हो — और जब कामगार प्रूफ PDF भेजते हैं तो विवाद भी रुकते हैं। नीचे से सीधे Play Store लिंक भेजें।",
      role_general: "सभी साथियों के लिए",
      role_roommate: "रूममेट्स के लिए",
      role_contractor: "ठेकेदार भाइयों के लिए",
      btn_share_whatsapp: "WhatsApp पर भेजें",
      btn_native_share: "अन्य ऐप से शेयर करें",
      btn_copy_play: "Play Store लिंक कॉपी करें",
      faq_title: "अक्सर पूछे जाने वाले सवाल",
      faq_sub: "ऑफ़लाइन उपयोग, डेटा सुरक्षा और बिना सब्सक्रिप्शन मॉडल के बारे में साफ़ जवाब।",
      faq_q1: "क्या Lebar Book सच में बिना इंटरनेट चलता है?",
      faq_a1:
        "हाँ। हाजिरी, OT, टाइमस्टैम्प फोटो प्रूफ, रूम स्प्लिट, उधार, बजट प्लानर, PDF रिपोर्ट व .zip बैकअप 100% बिना इंटरनेट काम करते हैं। रूममेट्स भी लोकल हॉटस्पॉट से डेटा सिंक कर सकते हैं।",
      faq_q2: "क्या इसमें कोई मासिक सब्सक्रिप्शन या छिपा चार्ज है?",
      faq_a2:
        "नहीं। ठेकेदार टीम मोड, फोटो PDF, बजट प्लानर, होम विजेट और .zip बैकअप सहित सारे फीचर पूरी तरह फ्री व खुले हैं। वर्तमान वर्ज़न में कोई विज्ञापन भी नहीं है।",
      faq_q3: "फोन बदलने या रीसेट होने पर डेटा कैसे बचेगा?",
      faq_a3:
        "क्योंकि डेटा सिर्फ आपके फोन में सेव रहता है, नया फोन लेने से पहले Settings -> पूरा बैकअप (.zip) सेव/शेयर करें दबाकर Google Drive या अपने WhatsApp में फाइल रख लें और नए फोन में 1 क्लिक में रिस्टोर करें।",
      faq_q4: "क्या आगे चलकर ऐप में विज्ञापन (Ads) आएंगे?",
      faq_a4:
        "शुरुआती रिलीज़ 100% विज्ञापन-मुक्त हैं। बहुत बाद के अपडेट में ऐप को बिना सब्सक्रिप्शन चलाए रखने के लिए हल्के विज्ञापन आएँ भी, तो डेटा प्राइवेसी पर असर नहीं होगा और Play Store पर पहले जानकारी दी जाएगी।",
      foot_copy:
        "Lebar Book (com.procsctools.lebarbook) · Jitendra Kumar · 100% फ्री, ऑफ़लाइन-फर्स्ट और बिना सब्सक्रिप्शन।",
      support_kicker: "सहायता केंद्र व डायरेक्ट सपोर्ट",
      support_title: "सहायता और संपर्क (Support)",
      support_intro:
        "कंपनी सैलरी मोड, रूम बुक QR/Wi-Fi सिंक, बजट प्लानर, .zip बैकअप रिस्टोर या Play Store अपडेट में मदद चाहिए? नीचे ईमेल लिखें या त्वरित गाइड पढ़ें।",
      support_card_title: "आधिकारिक सपोर्ट ईमेल",
      support_card_desc:
        "contact@procsctools.in पर ईमेल भेजते समय अपना ऐप वर्ज़न (Settings में देखें), फोन मॉडल और समस्या का छोटा विवरण या स्क्रीनशॉट जोड़ें। आमतौर पर 24 से 48 घंटे में जवाब मिलता है।",
      support_btn_email: "ईमेल भेजें: contact@procsctools.in",
      support_btn_copy: "ईमेल एड्रेस कॉपी करें",
      support_h2_guides: "1. त्वरित ऑफ़लाइन गाइड और समाधान",
      support_g1:
        "बैकअप और नया फोन ट्रांसफर: फोन बदलने से पहले रिपोर्ट -> सेटिंग्स -> पूरा बैकअप (.zip) सेव करें दबाकर Google Drive या WhatsApp में रखें। सभी प्रूफ व बिल फोटो ऑफ़लाइन रिस्टोर होते हैं।",
      support_g2:
        "रूम बुक QR स्कैन व Wi-Fi सिंक: सभी रूममेट्स को एक ही Wi-Fi या हॉटस्पॉट से जोड़ें, फिर Room Book -> सिंक / QR से बिना इंटरनेट के खर्चा व डिलीट एंट्री सिंक करें।",
      support_g3:
        "कंपनी सैलरी, Paid Sunday व OT: सैलरी सेटअप में मासिक वेतन, 28–31 कैलेंडर दिन (या 26/30 दिन), 1x/1.5x/2x OT और रविवार पेड छुट्टी चुनें।",
      support_g4:
        "पर्सनल बजट, चेकलिस्ट व विजेट: Tools -> चेकलिस्ट से खरीदे सामान सीधे रूम बुक में भेजें, बजट प्लानर में रोज़ की सुरक्षित खर्च सीमा देखें और Settings से होम स्क्रीन विजेट पिन करें।",
      support_h2_ads: "2. 100% फ्री ऐप — कोई सब्सक्रिप्शन नहीं",
      support_p_ads:
        "लेबर बुक कभी भी हाजिरी, सैलरी, PDF रिपोर्ट या रूम हिसाब पर मासिक सब्सक्रिप्शन (पेड लॉक) नहीं लगाएगा। वर्तमान Play Store रिलीज़ पूरी तरह विज्ञापन-मुक्त और ऑफ़लाइन-फर्स्ट है; यदि भविष्य में ऐप को फ्री रखने के लिए कोई वैकल्पिक विज्ञापन जुड़ेगा तो पहले प्राइवेसी पॉलिसी और Data Safety में उसकी पूरी जानकारी दी जाएगी।",
      support_h2_links: "3. Play Store, कानूनी पेज व आधिकारिक लिंक",
      privacy_kicker: "कानूनी जानकारी व Google Play Data Safety",
      privacy_title: "प्राइवेसी पॉलिसी (Privacy Policy)",
      privacy_intro:
        "लेबर बुक (Lebar Book) पूरी तरह ऑफ़लाइन-फर्स्ट Android ऐप है। आपकी हाजिरी, सैलरी रेट, ओवरटाइम, फोटो प्रूफ, रूम खर्चे, चेकलिस्ट, बजट और उधार खाता डेटा सिर्फ आपके फोन के लोकल स्टोरेज में सुरक्षित रहता है।",
      privacy_h2_1: "1. फोन में ही डेटा स्टोरेज व शून्य निजी डेटा बिक्री",
      privacy_p1:
        "इस ऐप में कोई लॉगिन अकाउंट या क्लाउड सर्वर नहीं है। हम आपकी व्यक्तिगत हाजिरी, पगार, रूम खर्च, फोटो, फोन नंबर या उधार रिकॉर्ड कभी इकट्ठा, सर्वर पर अपलोड या किसी को बेचते नहीं हैं।",
      privacy_h2_ads: "2. वर्तमान रिलीज़ में शून्य विज्ञापन व शून्य ट्रैकिंग",
      privacy_p_ads:
        "लेबर बुक के वर्तमान वर्ज़न में कोई भी थर्ड-पार्टी विज्ञापन SDK, विज्ञापन नेटवर्क या एनालिटिक्स ट्रैकर नहीं है। यदि भविष्य में बिना सब्सक्रिप्शन ऐप को फ्री रखने के लिए कोई हल्का विज्ञापन जोड़ा जाता है, तो रिलीज़ से पहले इस प्राइवेसी पॉलिसी व Google Play Data Safety को अपडेट किया जाएगा — और आपकी हाजिरी, सैलरी, रूम खर्च व उधार डेटा हमेशा फोन में ही सुरक्षित रहेगा।",
      privacy_h2_2: "3. अनुमतियों का सटीक उपयोग",
      privacy_li_cam:
        "कैमरा (CAMERA): केवल तब उपयोग होता है जब आप काम की प्रूफ फोटो, बिल फोटो या Room Book QR कोड स्कैन करते हैं।",
      privacy_li_voice:
        "बोलकर एंट्री (वैकल्पिक): माइक दबाने पर फोन की अपनी Google स्पीच सेवा आपकी आवाज़ को टेक्स्ट में बदलती है। लेबर बुक आवाज़ रिकॉर्ड या सेव नहीं करता और माइक की अनुमति नहीं माँगता; सिर्फ़ बना हुआ टेक्स्ट फोन में आज की एंट्री भरने के लिए उपयोग होता है।",
      privacy_li_bio:
        "बायोमेट्रिक (USE_BIOMETRIC): आपके द्वारा ऐप लॉक चालू करने पर फोन के फ़िंगरप्रिंट सिस्टम से लॉक खोलने और स्क्रीनशॉट सुरक्षा के लिए।",
      privacy_li_notif:
        "नोटिफिकेशन (POST_NOTIFICATIONS): फोन में ऑफ़लाइन चलने वाले शाम 8 बजे के हाजिरी रिमाइंडर के लिए।",
      privacy_li_net:
        "इंटरनेट (INTERNET): केवल Google Play In-App Updates / Review व आपके द्वारा लिंक खोलने पर उपयोग होता है। रूम बुक Wi-Fi सिंक बिना इंटरनेट के एक ही Wi-Fi/Hotspot वाले फोनों के बीच चलता है।",
      privacy_h2_3: "4. बैकअप, शेयरिंग और डेटा डिलीट",
      privacy_p3:
        "आपके डेटा पर 100% नियंत्रण आपका है। सेटिंग्स से कभी भी पूरा .zip बैकअप निकालें, अपनी मर्ज़ी से WhatsApp/PDF भेजें या मित्रों को शेयर करें, या ऐप का डेटा क्लियर / अनइंस्टॉल करके सारा रिकॉर्ड हमेशा के लिए हटा दें।",
      privacy_h2_4: "5. बच्चों की प्राइवेसी और संपर्क",
      privacy_p4:
        "यह ऐप वयस्क कामगारों और ठेकेदारों (18+) के लिए है; हम जानबूझकर 13 वर्ष से कम बच्चों का डेटा एकत्र नहीं करते। किसी भी सवाल या सहायता के लिए Jitendra Kumar से contact@procsctools.in पर ईमेल करें या lebarbook.procsctools.in/support.html पर जाएँ।",
      terms_kicker: "उपयोग की शर्तें व अस्वीकरण",
      terms_title: "नियम और शर्तें (Terms of Use)",
      terms_intro:
        "Lebar Book (com.procsctools.lebarbook) डाउनलोड या उपयोग करने पर नीचे दिए गए सरल नियम लागू होते हैं।",
      terms_h2_1: "1. व्यक्तिगत हिसाब और कैलकुलेटर सहायता",
      terms_p1:
        "यह ऐप वर्कर, ठेकेदार और रूममेट्स को हाजिरी, ओवरटाइम, खर्चे, बजट और उधार रिकॉर्ड रखने में मदद करता है। सभी गणनाएँ आपके द्वारा सेट रेट के आधार पर होती हैं — अंतिम सैलरी या नकद लेन-देन से पहले कृपया खुद भी मिलान करें।",
      terms_h2_2: "2. केवल व्यक्तिगत ऑफ़लाइन रजिस्टर",
      terms_p2:
        "Lebar Book कोई डिजिटल पेमेंट, UPI वॉलेट, पैसे ट्रांसफर या बैंकिंग सेवा नहीं देता है। ऐप में दर्ज उधार व चुकता एंट्री केवल व्यक्तिगत ऑफ़लाइन याददाश्त के लिए हैं।",
      terms_h2_3: "3. डेटा बैकअप की जिम्मेदारी",
      terms_p3:
        "सारा डेटा केवल आपके फोन में ऑफ़लाइन रहता है (कोई क्लाउड सर्वर नहीं है)। फोन खोने या रीसेट होने से पहले सेटिंग्स से नियमित .zip बैकअप सेव करना सुरक्षित रहेगा।",
      terms_h2_ads: "4. फ्री ऐप मॉडल व अपडेट्स",
      terms_p_ads:
        "Lebar Book में कोई मासिक सब्सक्रिप्शन नहीं बेचा जाता। वर्तमान Play Store वर्ज़न विज्ञापन-मुक्त और ऑफ़लाइन-फर्स्ट है। भविष्य में यदि कोई वैकल्पिक विज्ञापन जुड़ता है तो इसकी सूचना पहले प्राइवेसी पॉलिसी व Play Store पेज पर दी जाएगी।",
      terms_h2_4: "5. सहायता और संपर्क",
      terms_p4:
        "सहायता, समस्या रिपोर्ट या सुझाव के लिए ईमेल करें: contact@procsctools.in या देखें lebarbook.procsctools.in/support.html",
      err_title: "यह पेज उपलब्ध नहीं है",
      err_desc:
        "आप जो पेज खोलना चाहते हैं वह मौजूद नहीं है। मुख्य पेज पर जाएँ या Google Play Store खोलें।",
      btn_go_home: "होम पेज पर जाएँ",
    },
  };

  let currentRole = "general";

  function getInviteText() {
    const lang = document.documentElement.lang === "hi" ? "hi" : "en";
    return INVITE_MESSAGES[lang][currentRole] || INVITE_MESSAGES[lang].general;
  }

  function updateInviteUI() {
    const preview = document.getElementById("invite-preview-text");
    const waBtn = document.getElementById("share-wa-btn");
    const text = getInviteText();
    if (preview) {
      preview.textContent = text;
    }
    if (waBtn) {
      waBtn.setAttribute(
        "href",
        "https://wa.me/?text=" + encodeURIComponent(text)
      );
    }
  }

  function getInitialLang() {
    const fixed = document.documentElement.getAttribute("data-fixed-lang");
    if (fixed === "hi" || fixed === "en") return fixed;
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

    document.querySelectorAll("a[data-guides-link]").forEach((a) => {
      const slug = a.getAttribute("data-guides-link") || "";
      a.setAttribute("href", (safeLang === "hi" ? "/hi/guides/" : "/guides/") + slug);
    });

    document.querySelectorAll("img[data-guide-thumb]").forEach((img) => {
      const slug = img.getAttribute("data-guide-thumb");
      if (slug) {
        img.setAttribute("src", "/assets/guides/thumbs/" + safeLang + "/" + slug + ".webp");
      }
    });

    document.querySelectorAll(".lang-btn[data-lang]").forEach((btn) => {
      const active = btn.getAttribute("data-lang") === safeLang;
      btn.setAttribute("aria-pressed", active ? "true" : "false");
    });

    try {
      window.localStorage.setItem("lebar_lang", safeLang);
    } catch (_) {}

    updateInviteUI();
  }

  function initLang() {
    applyLang(getInitialLang());
    document.querySelectorAll(".lang-btn[data-lang]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const target = btn.getAttribute("data-lang");
        const root = document.documentElement;
        if (root.hasAttribute("data-fixed-lang")) {
          const alt = root.getAttribute("data-alt-" + target);
          try {
            window.localStorage.setItem("lebar_lang", target);
          } catch (_) {}
          if (alt && target !== root.getAttribute("data-fixed-lang")) {
            window.location.href = alt;
          }
          return;
        }
        applyLang(target);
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


  function initReveal() {
    const items = document.querySelectorAll(".reveal");
    if (!items.length) return;
    const reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce || !("IntersectionObserver" in window)) {
      items.forEach((el) => el.classList.add("is-visible"));
      return;
    }
    document.documentElement.classList.add("js-reveal");
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            io.unobserve(entry.target);
          }
        });
      },
      { rootMargin: "0px 0px -8% 0px", threshold: 0.08 }
    );
    items.forEach((el) => io.observe(el));
  }

  function initMobileCta() {
    const bar = document.getElementById("mobile-cta");
    const hero = document.querySelector(".hero");
    const final = document.querySelector(".final-cta");
    if (!bar || !hero) return;
    const update = () => {
      const pastHero = hero.getBoundingClientRect().bottom < 0;
      const atFinal = final && final.getBoundingClientRect().top < window.innerHeight;
      const show = pastHero && !atFinal;
      bar.classList.toggle("show", show);
      bar.setAttribute("aria-hidden", show ? "false" : "true");
      const link = bar.querySelector("a");
      if (link) link.tabIndex = show ? 0 : -1;
    };
    window.addEventListener("scroll", update, { passive: true });
    update();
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

  async function copyTextSafe(value) {
    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(value);
        return true;
      }
    } catch (_) {}
    try {
      const ta = document.createElement("textarea");
      ta.value = value;
      ta.setAttribute("readonly", "");
      ta.style.position = "fixed";
      ta.style.opacity = "0";
      document.body.appendChild(ta);
      ta.select();
      const ok = document.execCommand("copy");
      document.body.removeChild(ta);
      return ok;
    } catch (_) {
      return false;
    }
  }

  function initCopyButtons() {
    document.querySelectorAll(".copy-btn[data-copy]").forEach((btn) => {
      btn.addEventListener("click", async () => {
        const value = btn.getAttribute("data-copy");
        const feedbackId = btn.getAttribute("data-feedback-id");
        const feedbackEl = feedbackId ? document.getElementById(feedbackId) : null;
        if (!value) return;

        const copied = await copyTextSafe(value);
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

  function initShareControls() {
    document.querySelectorAll(".role-pill[data-role]").forEach((pill) => {
      pill.addEventListener("click", () => {
        currentRole = pill.getAttribute("data-role") || "general";
        document.querySelectorAll(".role-pill[data-role]").forEach((p) => {
          p.setAttribute("aria-pressed", p === pill ? "true" : "false");
        });
        updateInviteUI();
      });
    });

    const nativeBtn = document.getElementById("native-share-btn");
    const heroShareBtn = document.getElementById("hero-share-btn");
    const feedbackEl = document.getElementById("share-feedback");

    async function triggerNativeOrCopy() {
      const text = getInviteText();
      if (navigator.share) {
        try {
          await navigator.share({
            title: "Lebar Book",
            text: text,
            url: PLAY_STORE_URL,
          });
          return;
        } catch (_) {}
      }
      const ok = await copyTextSafe(text);
      if (feedbackEl) {
        const isHi = document.documentElement.lang === "hi";
        feedbackEl.textContent = ok
          ? isHi
            ? "शेयर संदेश व Play Store लिंक कॉपी हो गया!"
            : "Invite message & Play Store link copied!"
          : PLAY_STORE_URL;
      }
    }

    if (nativeBtn) {
      nativeBtn.addEventListener("click", triggerNativeOrCopy);
    }
    if (heroShareBtn) {
      heroShareBtn.addEventListener("click", () => {
        const section = document.getElementById("share-app");
        if (section) {
          section.scrollIntoView({ behavior: "smooth" });
        }
      });
    }

    updateInviteUI();
  }

  document.addEventListener("DOMContentLoaded", () => {
    initLang();
    initScreenSwitcher();
    initMobileMenu();
    initReveal();
    initMobileCta();
    initCopyButtons();
    initShareControls();
  });
})();
