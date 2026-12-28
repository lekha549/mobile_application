import 'package:flutter/widgets.dart';

enum ScreenSizeClass { compact, medium, expanded }

class Responsive {
  Responsive._();

  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = 960;

  static ScreenSizeClass of(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width >= expandedBreakpoint) return ScreenSizeClass.expanded;
    if (width >= mediumBreakpoint) return ScreenSizeClass.medium;
    return ScreenSizeClass.compact;
  }

  static bool isCompact(BuildContext context) =>
      of(context) == ScreenSizeClass.compact;

  static bool isMedium(BuildContext context) =>
      of(context) == ScreenSizeClass.medium;

  static bool isExpanded(BuildContext context) =>
      of(context) == ScreenSizeClass.expanded;

  static int gridColumns(double width) {
    if (width >= 1200) return 4;
    if (width >= 860) return 3;
    if (width >= 560) return 2;
    return 1;
  }
}
