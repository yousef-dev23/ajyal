import 'package:flutter/widgets.dart';

/// 4-point spacing scale and shared radii. Use these instead of raw numbers.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  /// Minimum touch target (Material accessibility guideline).
  static const double minTouchTarget = 48;

  /// Comfortable reading width for forms and detail pages.
  static const double maxContentWidth = 1200;
  static const double maxFormWidth = 560;

  static const gapXs = SizedBox(width: xs, height: xs);
  static const gapSm = SizedBox(width: sm, height: sm);
  static const gapMd = SizedBox(width: md, height: md);
  static const gapLg = SizedBox(width: lg, height: lg);
  static const gapXl = SizedBox(width: xl, height: xl);

  /// Page padding that grows with the screen width.
  static EdgeInsets pagePadding(double width) => EdgeInsets.symmetric(
    horizontal: width < 600 ? md : (width < 1024 ? lg : xl),
    vertical: width < 600 ? md : lg,
  );
}
