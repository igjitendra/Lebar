import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_palette.dart';

class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.present,
    required this.halfDay,
    required this.absent,
    required this.proof,
    required this.holiday,
    required this.muted,
    required this.cardBorder,
  });

  final Color present;
  final Color halfDay;
  final Color absent;
  final Color proof;
  final Color holiday;
  final Color muted;
  final Color cardBorder;

  static const light = AppTokens(
    present: AppPalette.presentGreen,
    halfDay: AppPalette.halfDayAmber,
    absent: AppPalette.absentRed,
    proof: AppPalette.proofBlue,
    holiday: AppPalette.holidayCyan,
    muted: Color(0xFF6B7280),
    cardBorder: Color(0x14000000),
  );

  static const dark = AppTokens(
    present: AppPalette.presentGreen,
    halfDay: AppPalette.halfDayAmber,
    absent: AppPalette.absentRed,
    proof: AppPalette.proofBlue,
    holiday: AppPalette.holidayCyan,
    muted: Color(0xFF9CA3AF),
    cardBorder: Color(0x14FFFFFF),
  );

  @override
  AppTokens copyWith({
    Color? present,
    Color? halfDay,
    Color? absent,
    Color? proof,
    Color? holiday,
    Color? muted,
    Color? cardBorder,
  }) => AppTokens(
    present: present ?? this.present,
    halfDay: halfDay ?? this.halfDay,
    absent: absent ?? this.absent,
    proof: proof ?? this.proof,
    holiday: holiday ?? this.holiday,
    muted: muted ?? this.muted,
    cardBorder: cardBorder ?? this.cardBorder,
  );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      present: Color.lerp(present, other.present, t)!,
      halfDay: Color.lerp(halfDay, other.halfDay, t)!,
      absent: Color.lerp(absent, other.absent, t)!,
      proof: Color.lerp(proof, other.proof, t)!,
      holiday: Color.lerp(holiday, other.holiday, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
    );
  }
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
