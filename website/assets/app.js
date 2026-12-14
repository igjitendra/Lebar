(function () {
  "use strict";

  const I18N = {
    en: {
      brand_name: "Lebar Book",
      nav_features: "Features",
      nav_screens: "Screenshots",
      nav_privacy: "Privacy Policy",
      nav_terms: "Terms",
      hero_title: "Work ledger, room splits, and udhaar — without internet.",
      hero_lead:
        "Track daily attendance, overtime salary, timestamped proof photos, roommate expenses, shopping checklists, and personal udhaar completely offline in Hindi or English.",
      btn_download_apk: "Download Android APK (v1.0.9)",
      btn_view_screens: "View Screenshots",
      hero_meta: "Free · No Ads · Works 100% Offline (Android 7.0+)",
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
        "Lebar Book (com.procsctools.lebarbook) · Jitendra Kumar · Free, Offline & Zero Ads.",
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
        "Because Lebar Book stores everything offline with zero cloud servers, losing or wiping your phone without exporting a .zip backup means records cannot be recovered remotely. Keep regular backups inside Google Drive or safe storage via Settings -> Backup.",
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
      nav_privacy: "प्राइवेसी पॉलिसी",
      nav_terms: "नियम व शर्तें",
      hero_title: "हाजिरी, रूम खर्च और उधार खाता — बिना इंटरनेट के।",
      hero_lead:
        "रोज़ की हाजिरी, ओवरटाइम सैलरी, तारीख-समय वाली प्रूफ फोटो, रूममेट्स का हिसाब, खरीददारी चेकलिस्ट और उधार खाता सीधे फोन में रखें — हिंदी व English में।",
      btn_download_apk: "Android APK डाउनलोड करें (v1.0.9)",
      btn_view_screens: "स्क्रीनशॉट देखें",
      hero_meta: "100% फ्री · कोई विज्ञापन नहीं · बिना इंटरनेट चले (Android 7.0+)",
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
    initMobileMenu();
  });
})();
