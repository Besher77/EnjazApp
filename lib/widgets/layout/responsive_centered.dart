import 'package:enjaz_app/core/utils/responsive.dart';
import 'package:flutter/material.dart';

/// Constrains width on tablet / desktop for a centered SaaS-style column.
class ResponsiveCentered extends StatelessWidget {
  const ResponsiveCentered({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxW = AppBreakpoint.contentMaxWidth(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: child,
      ),
    );
  }
}
