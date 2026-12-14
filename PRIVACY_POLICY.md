# Privacy Policy — Lebar Book (`com.procsctools.lebarbook`)

**Effective Date:** December 14, 2026  
**Developer & Support Email:** `contact@procsctools.in` (Jitendra Kumar)  
**Website:** https://lebarbook.procsctools.in  
**Support URL:** https://lebarbook.procsctools.in/support.html  
**Privacy Policy URL:** https://lebarbook.procsctools.in/privacy.html  
**Terms of Use URL:** https://lebarbook.procsctools.in/terms.html  
**GitHub Repository:** https://github.com/igjitendra/Lebar

## 1. Overview & On-Device Storage
**Lebar Book** ("लेबर बुक") is built with an **Offline-First** architecture. Your attendance register, overtime calculations, salary rates, photo proofs, room expenses, shopping checklists, and Udhaar Khata ledger stay **exclusively on your Android device** inside private local app storage.

## 2. Personal Data & Zero Ledger Selling
- **No Cloud Account or Ledger Collection:** We do **not** require registration and never collect, upload, store on external servers, or sell your name, phone numbers, salary figures, attendance entries, room expenses, photos, or contacts.
- **User-Initiated Sharing Only:** PDF reports, WhatsApp text summaries, Room Book QR/Wi-Fi local sync, and `.zip` backups occur only when explicitly triggered by you.

## 3. Advertising Policy & Upcoming Google AdMob Roadmap
Lebar Book contains **zero monthly subscriptions**. Initial versions (`v1.0.x`) ship without active ad SDKs. To keep every feature permanently free as updates grow, upcoming versions will integrate **Google AdMob** in non-intrusive placements (bottom summary banners away from primary buttons, clearly labeled native cards, and occasional post-export interstitials after finishing a PDF/report export).

Once AdMob is enabled in future updates:
- **Ad Telemetry Only:** Google Mobile Ads SDK may automatically process Device/Other IDs (`AD_ID`), approximate IP-derived region, basic ad interaction events, and crash telemetry solely for ad serving, frequency capping, and fraud prevention under Google's Privacy & Terms (`https://policies.google.com/technologies/ads`).
- **Ledger Stays Isolated:** Google AdMob never reads or accesses your attendance, wage rates, room splits, proof photos, or Udhaar Khata records.
- **Opt-Out Control:** You can opt out of personalized ads or reset/delete your Advertising ID anytime via **Android Settings → Google → Ads**.

## 4. Permissions Used
- **Camera (`CAMERA`) / Media Picker:** Used only when you attach timestamped proof photos, expense bills, or scan a roommate's offline QR code.
- **Biometric Authentication (`USE_BIOMETRIC`):** Optional on-device fingerprint/PIN lock handled directly by Android's biometric prompt.
- **Notifications (`POST_NOTIFICATIONS`):** Optional offline local daily attendance reminder scheduled on-device (default 8:00 PM).
- **Internet (`INTERNET`):** Used for GitHub Releases version update checks (`api.github.com/repos/igjitendra/Lebar/releases/latest`) and, in upcoming AdMob-enabled releases, loading non-blocking ads. Local Room Book Wi-Fi sync connects strictly peer-to-peer over your local Wi-Fi or mobile hotspot without internet servers.
- **Install Packages (`REQUEST_INSTALL_PACKAGES`):** Included only in direct GitHub APK builds for in-app OTA `.apk` updates; stripped from Google Play Store `.aab` submissions.

## 5. Backups & Data Deletion
Export a full `.zip` backup (including local databases and proof photos) anytime via **Settings → Backup**, restore onto any device offline, or uninstall / clear app storage to permanently erase all local records.

## 6. Children's Privacy & Contact
Lebar Book is designed for working adults and contractors (18+) and does not knowingly collect personal data from children under 13.

For support, privacy inquiries, or Play Store compliance verification, contact **`contact@procsctools.in`** or visit **https://lebarbook.procsctools.in/support.html**.
