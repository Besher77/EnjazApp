import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_type.dart';
import 'package:enjaz_app/widgets/achievements/achievement_image_gallery.dart';
import 'package:enjaz_app/widgets/achievements/achievement_image_thumb.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Animated list card for one achievement.
class AchievementCard extends StatelessWidget {
  // ignore: prefer_const_constructors_in_immutables — optional callbacks are not const.
  AchievementCard({
    super.key,
    required this.item,
    required this.animationIndex,
    this.canMutate = true,
    this.onEdit,
    this.onDelete,
  });

  final AchievementModel item;
  final int animationIndex;
  final bool canMutate;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final loc = Get.locale?.toString() ?? 'en_US';
    final dateStr = DateFormat.yMMMd(loc).format(item.date);

    // Keep entrance short — long staggered durations made long lists feel sluggish.
    final staggerMs = (animationIndex.clamp(0, 5)) * 18;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 140 + staggerMs),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 24),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: scheme.surface,
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _typeChip(context, item.type),
                  const Spacer(),
                  if (canMutate) ...[
                    IconButton(
                      tooltip: 'achievement_action_edit'.tr,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: onEdit,
                    ),
                    IconButton(
                      tooltip: 'achievement_action_delete'.tr,
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: scheme.error,
                      ),
                      onPressed: onDelete,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                dateStr,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
              if (item.attachments.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: SizedBox(
                    height: 64,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: item.attachments.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        return AchievementImageThumb(
                          attachment: item.attachments[i],
                          size: 64,
                          borderRadius: 10,
                          onTap: () => showAchievementImageGallery(
                            context,
                            attachments: item.attachments,
                            initialIndex: i,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeChip(BuildContext context, AchievementType type) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        type.trKey.tr,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
