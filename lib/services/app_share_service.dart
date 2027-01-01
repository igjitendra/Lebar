import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:share_plus/share_plus.dart';

enum ShareAudience { worker, roommate, contractor }

/// Central helper for generating referral invites, Play Store links, and
/// WhatsApp share footers across all modules.
class AppShareService {
  const AppShareService._();

  /// Hindi/English keep following the [hindi] flag from the caller; any other
  /// app language uses the language selected in Settings.
  static AppStrings _strings(bool hindi) {
    final cur = AppStrings.current;
    if (cur.lang == 'hi' || cur.lang == 'en') {
      return AppStrings(lang: hindi ? 'hi' : 'en');
    }
    return cur;
  }

  static String buildInviteMessage({
    required ShareAudience audience,
    required bool hindi,
  }) {
    final s = _strings(hindi);
    final body = switch (audience) {
      ShareAudience.worker => s.t(
        'रोज़ की हाजिरी, कंपनी सैलरी (28–31 दिन + Paid Sunday), ओवरटाइम, तारीख-समय वाली फोटो प्रूफ और बजट प्लानर — सब 100% फ्री व बिना इंटरनेट के *Lebar Book* में रखें!',
        'Track daily attendance, company salary (28–31d & Paid Sunday), overtime, timestamped proof photos, udhaar & monthly budget — 100% free & offline on *Lebar Book*!',
      ),
      ShareAudience.roommate => s.t(
        'रूम के राशन, दूध, सब्जी, गैस और किराए का पक्का हिसाब अब *Lebar Book* पर रखें! गाँव जाने पर टिक हटाएँ और सिर्फ QR स्कैन करके सबके फोन में बराबर हिसाब देखें।',
        'Split room ration, milk, gas & rent cleanly with *Lebar Book*! Exclude roommates away at home and sync across phones via QR scan without internet.',
      ),
      ShareAudience.contractor => s.t(
        'साइट के सभी मिस्त्री व मजदूरों की हाजिरी, खर्ची, ओवरटाइम और फोटो प्रूफ सहित PDF रिपोर्ट एक ही ऑफ़लाइन ऐप *Lebar Book* में संभालें — बिना किसी सब्सक्रिप्शन के!',
        'Manage worker attendance, advances, overtime & photo-proof PDF reports for your whole crew in one offline app — *Lebar Book* (zero subscriptions)!',
      ),
    };
    final download = s.t('📲 Play Store से डाउनलोड करें:', '📲 Download on Google Play:');
    return '$body\n\n$download\n${AppStrings.playStoreUrl}';
  }

  /// Appended to WhatsApp text summaries (Room Settlement, Udhaar, Checklist,
  /// Budget, Contractor Payroll) to drive organic Play Store discovery.
  static String textShareFooter({required bool hindi}) {
    final s = _strings(hindi);
    final base = s.t('हिसाब बनाया गया: Lebar Book App से', 'Made with Lebar Book App');
    final linkLabel = s.t('📲 डाउनलोड करें:', '📲 Download free:');
    return '$base\n$linkLabel ${AppStrings.playStoreUrl}';
  }

  static Future<void> shareInvite(
    BuildContext context, {
    required ShareAudience audience,
    required bool hindi,
  }) async {
    final msg = buildInviteMessage(audience: audience, hindi: hindi);
    await Share.share(
      msg,
      subject: _strings(hindi).t(
        'Lebar Book - हाजिरी, रूम खर्च व उधार ऐप',
        'Lebar Book - Offline Attendance & Room Split App',
      ),
    );
    if (context.mounted) {
      AppReviewService.triggerFromContext(context, positiveExport: true);
    }
  }

  static Future<void> copyPlayStoreUrl(
    BuildContext context,
    AppStrings strings,
  ) async {
    await Clipboard.setData(const ClipboardData(text: AppStrings.playStoreUrl));
    if (!context.mounted) return;
    HapticFeedback.selectionClick();
    AppToast.show(context, strings.linkCopiedMsg(AppStrings.playStoreUrl));
  }
}
