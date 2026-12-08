import 'package:flutter/material.dart';

/// Brand and semantic colors.
///
/// Deep olive-teal (growth, community) with a warm sand accent, chosen to
/// stay calm and readable for long working sessions in both themes.
abstract final class AppColors {
  static const brand = Color(0xFF0E6E66);
  static const brandDark = Color(0xFF0A4F4A);
  static const accent = Color(0xFFC8892B);

  // Semantic status colors (used by StatusChip, snackbars, charts).
  static const success = Color(0xFF1B7F4B);
  static const warning = Color(0xFFB7791F);
  static const danger = Color(0xFFB3261E);
  static const info = Color(0xFF2B6CB0);
  static const neutral = Color(0xFF6B7280);

  /// Lighter tint of a semantic color, readable on dark surfaces.
  static Color onDark(Color c) => Color.lerp(c, Colors.white, 0.35)!;
}
