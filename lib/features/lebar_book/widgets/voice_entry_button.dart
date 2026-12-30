import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/utils/voice_entry_parser.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/speech_input_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

/// 🎤 "आज हाजिर, 2 घंटे ओवरटाइम, 500 खर्ची" → today's entry.
class VoiceEntryButton extends StatelessWidget {
  const VoiceEntryButton({super.key});

  static String _statusLabel(AttendanceStatus s, AppStrings strings) =>
      switch (s) {
        AttendanceStatus.present => strings.hindi ? 'हाजिर (P)' : 'Present (P)',
        AttendanceStatus.halfDay =>
          strings.hindi ? 'आधा दिन (HD)' : 'Half Day (HD)',
        AttendanceStatus.absent => strings.hindi ? 'छुट्टी (A)' : 'Absent (A)',
        AttendanceStatus.paidHoliday =>
          strings.hindi ? 'पेड छुट्टी (PH)' : 'Paid Holiday (PH)',
      };

  Future<void> _start(BuildContext context) async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final strings = settings.strings;

    String? heard;
    try {
      heard = await SpeechInputService.listen(
        hindi: strings.hindi,
        prompt: strings.voicePrompt,
      );
    } on SpeechUnavailableException {
      if (context.mounted) {
        AppToast.show(context, strings.voiceUnavailable, isError: true);
      }
      return;
    }
    if (heard == null || !context.mounted) return;

    final draft = VoiceEntryParser.parse(heard);
    if (draft.isEmpty) {
      AppToast.show(context, strings.voiceNotUnderstood(heard), isError: true);
      return;
    }

    final today = AppDateUtils.dateOnly(DateTime.now());
    final existing = attendance.entryForDate(today);
    final status =
        draft.status ??
        (existing != null && existing.status != AttendanceStatus.absent
            ? existing.status
            : AttendanceStatus.present);
    final ot = status == AttendanceStatus.absent
        ? 0.0
        : (draft.otHours ?? existing?.otHours ?? 0.0);
    final advance = draft.advanceAmount ?? existing?.advanceAmount ?? 0.0;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final tokens = ctx.tokens;
        Widget row(String label, String value, {bool changed = true}) =>
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label, style: TextStyle(color: tokens.muted)),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontWeight: changed ? FontWeight.w900 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
        return AlertDialog(
          icon: Icon(LucideIcons.mic, color: ctx.colors.primary),
          title: Text(strings.voiceConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '“$heard”',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: tokens.muted,
                ),
              ),
              const Divider(height: 20),
              row(
                strings.hindi ? 'हाजिरी' : 'Attendance',
                _statusLabel(status, strings),
                changed: draft.status != null,
              ),
              row(
                'OT',
                AppFormatters.formatHoursVerbose(ot, hindi: strings.hindi),
                changed: draft.otHours != null,
              ),
              row(
                strings.hindi ? 'खर्ची' : 'Advance',
                AppFormatters.formatInr(advance),
                changed: draft.advanceAmount != null,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(strings.save),
            ),
          ],
        );
      },
    );
    if (ok != true || !context.mounted) return;

    HapticFeedback.mediumImpact();
    await attendance.saveEntry(
      date: today,
      status: status,
      otHours: ot,
      advanceAmount: advance,
      note: existing?.note ?? '',
      photoPaths: existing?.photoPaths ?? const [],
      settings: settings,
    );
    if (context.mounted) AppToast.show(context, strings.entrySavedMsg);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final strings = context.watch<SettingsController>().strings;
    return Tooltip(
      message: strings.voiceTooltip,
      child: ExpressSquish(
        haptic: true,
        onTap: () => _start(context),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
          ),
          child: Icon(LucideIcons.mic, size: 17, color: scheme.primary),
        ),
      ),
    );
  }
}
