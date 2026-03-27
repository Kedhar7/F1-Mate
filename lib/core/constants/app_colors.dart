import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color f1Red = Color(0xFFE10600);
  static const Color f1RedDark = Color(0xFFB80500);
  static const Color primary = f1Red;

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color divider = Color(0xFFE5E5EA);
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Position badges
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);

  // Tire compounds
  static const Color tireSoft = Color(0xFFFF3333);
  static const Color tireMedium = Color(0xFFFFC906);
  static const Color tireHard = Color(0xFFFFFFFF);
  static const Color tireIntermediate = Color(0xFF43B02A);
  static const Color tireWet = Color(0xFF0067AD);

  // Fastest lap
  static const Color fastestLap = Color(0xFF9B59B6);

  // Status
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color error = Color(0xFFFF3B30);

  // 2025 F1 team colors (keyed by Ergast constructor ID)
  static const Map<String, Color> teamColors = {
    'red_bull': Color(0xFF3671C6),
    'mercedes': Color(0xFF27F4D2),
    'ferrari': Color(0xFFE8002D),
    'mclaren': Color(0xFFFF8000),
    'aston_martin': Color(0xFF229971),
    'alpine': Color(0xFF0093CC),
    'williams': Color(0xFF64C4FF),
    'rb': Color(0xFF6692FF),
    'sauber': Color(0xFF52E252),
    'kick_sauber': Color(0xFF52E252),
    'haas': Color(0xFFB6BABD),
  };

  /// Returns the team color for a given constructor ID.
  static Color teamColor(String constructorId) {
    return teamColors[constructorId.toLowerCase()] ?? textSecondary;
  }
}
