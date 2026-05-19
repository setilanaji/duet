import 'package:flutter/widgets.dart';

/// Single source of truth for layout breakpoints across the app. Designed
/// around the Material 3 window-size classes — three zones plus helpers.
///
/// - **compact**:  width < 600  (phones, narrow web)
/// - **medium**:   600 ≤ width < 1024  (tablets, half-screen web)
/// - **expanded**: width ≥ 1024  (laptops, desktop, full-screen web)
///
/// The expanded threshold is also where the AppShell switches from bottom
/// navigation to the persistent sidebar. Keeping them aligned avoids the
/// "phone-chrome with desktop-grid" dead zone the older code had.
class Breakpoints {
  Breakpoints._();

  static const double compactMax = 600;
  static const double mediumMax = 1024;

  /// Max content width on extra-wide displays. Used by AppShell.
  static const double contentMax = 1340;

  static bool isCompact(double width) => width < compactMax;
  static bool isMedium(double width) =>
      width >= compactMax && width < mediumMax;
  static bool isExpanded(double width) => width >= mediumMax;

  /// Convenience: column count for [DuetGrid]-style flex layouts.
  static int columns(
    double width, {
    int compact = 1,
    int medium = 2,
    int expanded = 3,
  }) {
    if (width < compactMax) return compact;
    if (width < mediumMax) return medium;
    return expanded;
  }

  /// Reads the [BuildContext]'s viewport width via MediaQuery.
  static double viewport(BuildContext context) =>
      MediaQuery.of(context).size.width;
}
