import 'package:enjaz_app/core/constants/app_assets.dart';
import 'package:flutter/material.dart';

/// شعار التطبيق من [AppAssets.logo].
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.height = 80,
    this.width,
    this.fit = BoxFit.contain,
    this.borderRadius = 20,
  });

  final double height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        AppAssets.logo,
        height: height,
        width: width,
        fit: fit,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) {
          return Icon(Icons.layers_rounded, size: height * 0.6);
        },
      ),
    );
  }
}
