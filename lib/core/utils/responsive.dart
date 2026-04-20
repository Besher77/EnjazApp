import 'package:flutter/material.dart';

/// Breakpoints for responsive layouts (mobile / tablet / desktop web).
enum AppBreakpoint {
  compact,
  medium,
  expanded;

  static AppBreakpoint of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 600) return AppBreakpoint.compact;
    if (w < 900) return AppBreakpoint.medium;
    return AppBreakpoint.expanded;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == AppBreakpoint.compact;

  /// Max content width on large screens (SaaS-style centered column).
  static double contentMaxWidth(BuildContext context) {
    switch (of(context)) {
      case AppBreakpoint.compact:
        return double.infinity;
      case AppBreakpoint.medium:
        return 560;
      case AppBreakpoint.expanded:
        return 720;
    }
  }
}
