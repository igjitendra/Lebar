# Privacy Policy — Lebar Book (`com.procsctools.lebarbook`)

**Effective Date:** December 30, 2026  
**Developer & Support Email:** `contact@procsctools.in` (Jitendra Kumar)  
**Website:** https://lebarbook.procsctools.in  
**Support URL:** https://lebarbook.procsctools.in/support.html  
**Privacy Policy URL:** https://lebarbook.procsctools.in/privacy.html  
**Terms of Use URL:** https://lebarbook.procsctools.in/terms.html  
**GitHub Repository:** https://github.com/igjitendra/Lebar

## 1. Overview & On-Device Storage
**Lebar Book** ("लेबर बुक") is built with an **Offline-First** architecture. Your attendance register, overtime calculations, salary rates, photo proofs, room expenses, shopping checklists, and Udhaar Khata records stay **exclusively on your Android device** inside private local storage.

## 2. Personal Data & Zero Ads / Tracking in Current Releases
- **No Cloud Account or Ledger Collection:** We do **not** require login accounts and never collect, upload, store on external servers, or sell your name, phone numbers, wages, attendance entries, room expenses, photos, or contacts.
- **Zero Ads & Zero Ad Trackers Currently:** Current releases contain **no advertising SDKs** and **no paid subscriptions**. If optional ad-supported sustainability is ever added in a future update, this Privacy Policy and Google Play Data Safety disclosures will be updated before release.
- **On-Device QR Scanning & Official Play Services:** Room Book QR scanning uses bundled on-device barcode recognition (`Google ML Kit`). App updates use official `Google Play In-App Updates` directly through Google Play Services (`AppInfo` diagnostics/update metadata handled under Google Play Services Privacy Policy).
- **User-Initiated Sharing Only:** PDF reports, WhatsApp summaries, Room Book local Wi-Fi sync (peer-to-peer on the same router/hotspot), and `.zip` backups happen only when explicitly started by you.

## 3. Permissions Used
- **Camera (`CAMERA`):** Used only when you attach timestamped work/bill proof photos or scan a roommate's offline QR code.
- **Voice Entry (optional, no permission):** When you tap the mic, Android's built-in speech service (Google) turns your words into text. Lebar Book does not record or store audio and needs no microphone permission; only the recognised text is used on-device to fill today's entry.
- **Biometric Authentication (`USE_BIOMETRIC` / `USE_FINGERPRINT`):** Optional on-device fingerprint/PIN lock handled directly by Android's system biometric prompt.
- **Notifications (`POST_NOTIFICATIONS`):** Optional offline local daily attendance reminder scheduled on-device (default 8:00 PM).
- **Internet (`INTERNET`) & Network State (`ACCESS_NETWORK_STATE`):** Used for Google Play In-App Updates (`AppUpdateManager`) and opening support or policy links when tapped by you. Local Room Book Wi-Fi sync connects strictly peer-to-peer over your local Wi-Fi or mobile hotspot without internet servers.

## 4. Backups & Data Deletion
Export a full `.zip` backup (including local records and proof photos) anytime via **Settings → Backup**, optionally lock it with a password (AES-encrypted .zip), restore onto any device offline, or uninstall / clear app storage to permanently erase all local records.

## 5. Children's Privacy & Contact
Lebar Book is designed for working adults and contractors (18+) and does not knowingly collect personal data from children under 13.

For support, privacy inquiries, or Play Store compliance verification, contact **`contact@procsctools.in`** or visit **https://lebarbook.procsctools.in/support.html**.
