import 'package:flutter/material.dart';

/// Layout breakpoints shared by the whole app.
abstract final class Breakpoints {
  /// Below this width: phone layout (drawer + bottom navigation, cards).
  static const double mobile = 600;

  /// From [mobile] up to this width: tablet layout (navigation rail).
  /// Above it: desktop layout (full sidebar, tables).
  static const double desktop = 1024;
}

/// Custom Dart extension (framework requirement).
///
/// Names avoid GetX's own BuildContext extension (`theme`, `textTheme`,
/// `isTablet`), which is visible wherever `package:get` is imported.
extension ContextX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isMobile => screenWidth < Breakpoints.mobile;
  bool get isMediumScreen =>
      screenWidth >= Breakpoints.mobile && screenWidth < Breakpoints.desktop;
  bool get isDesktop => screenWidth >= Breakpoints.desktop;

  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
