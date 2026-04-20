import 'package:flutter/material.dart';

/// Design-system spacing scale (8pt grid).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Standard horizontal padding for form / page content.
  static EdgeInsets pagePadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final h = w >= 900 ? lg : md;
    return EdgeInsets.symmetric(horizontal: h, vertical: md);
  }
}
