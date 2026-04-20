import 'package:enjaz_app/modules/achievements/model/achievement_attachment.dart';
import 'package:flutter/material.dart';

/// معاينة مربعة لمرفق صورة (شبكة / نطاق / بطاقة).
class AchievementImageThumb extends StatelessWidget {
  const AchievementImageThumb({
    super.key,
    required this.attachment,
    this.size = 88,
    this.borderRadius = 12,
    this.onTap,
  });

  final AchievementAttachment attachment;
  final double size;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget child;
    final url = attachment.downloadUrl;
    if (url != null && url.isNotEmpty) {
      child = Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        loadingBuilder: (context, w, event) {
          if (event == null) return w;
          final total = event.expectedTotalBytes;
          return SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: total != null && total > 0
                      ? event.cumulativeBytesLoaded / total
                      : null,
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _placeholder(scheme, size),
      );
    } else if (attachment.localPreviewBytes != null) {
      child = Image.memory(
        attachment.localPreviewBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _placeholder(scheme, size),
      );
    } else {
      child = _placeholder(scheme, size);
    }

    Widget tile = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
    if (onTap != null) {
      tile = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: tile,
        ),
      );
    }
    return tile;
  }

  static Widget _placeholder(ColorScheme scheme, double size) {
    return Container(
      width: size,
      height: size,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        size: size * 0.35,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
