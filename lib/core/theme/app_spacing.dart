import 'package:material_ui/material_ui.dart';

/// Spacing, radius and breakpoint tokens. Screens must use these instead of
/// magic numbers so the design stays consistent across Android and web.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: xxl,
    vertical: xl,
  );
  static const EdgeInsets screenPaddingCompact = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: lg,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 20;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  static const double maxContentWidth = 1200;
  static const double maxFormWidth = 440;
}

/// Responsive breakpoints (logical pixels).
class Breakpoints {
  const Breakpoints._();

  static const double mobile = 600;
  static const double tablet = 1024;
  static const double desktop = 1440;

  static bool isMobile(double width) => width < mobile;
  static bool isTablet(double width) => width >= mobile && width < tablet;
  static bool isDesktop(double width) => width >= tablet;

  static EdgeInsets horizontalPadding(double width) {
    if (width >= Breakpoints.tablet) return AppSpacing.screenPadding;
    return AppSpacing.screenPaddingCompact;
  }

  /// Number of grid columns for property cards.
  static int gridColumns(double width) {
    if (width >= 1400) return 4;
    if (width >= 1024) return 3;
    if (width >= 700) return 2;
    return 1;
  }
}
