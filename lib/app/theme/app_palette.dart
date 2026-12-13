import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette._();

  static const emerald = Color(0xFF16A34A);
  static const violet = Color(0xFF7C3AED);
  static const blue = Color(0xFF2563EB);
  static const amber = Color(0xFFD97706);
  static const crimson = Color(0xFFDC2626);

  static const List<Color> accentOptions = [
    emerald,
    blue,
    violet,
    amber,
    crimson,
  ];

  // Semantic attendance & balance tokens
  static const presentGreen = Color(0xFF22C55E);
  static const halfDayAmber = Color(0xFFF59E0B);
  static const absentRed = Color(0xFFEF4444);
  static const proofBlue = Color(0xFF3B82F6);
  static const holidayCyan = Color(0xFF06B6D4);

  // Dark / Light surface palette inspired by Streak
  static const darkBackground = Color(0xFF0D0D0D);
  static const darkCard = Color(0xFF1A1A1A);
  static const darkElevated = Color(0xFF242428);
  static const darkBorder = Color(0xFF2C2C30);

  static const lightBackground = Color(0xFFF5F6FA);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightElevated = Color(0xFFEDEDF3);
  static const lightBorder = Color(0xFFE2E2EC);
}
