import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/achievements/controller/achievement_controller.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:enjaz_app/widgets/achievements/achievement_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// قائمة الإنجازات — تحميل عبر شريط ترفيع دون حجب الصفحة بالكامل.
class AchievementsListView extends GetView<AchievementController> {
  const AchievementsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    if (args is! AchievementScreenArgs) {
      return Scaffold(
        appBar: AppBar(title: Text('achievement_list_title'.tr)),
        body: const SizedBox.shrink(),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final subtitle = args.studentDisplayName;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.5),
      appBar: AppBar(
        title: Text('achievement_list_title'.tr),
        bottom: subtitle != null
            ? PreferredSize(
                preferredSize: const Size.fromHeight(32),
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 8,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ),
              )
            : null,
        actions: [
          Obx(() {
            // اقرأ Rx دائماً أولاً — تجنب إيقاف التقييم القصير حتى لا يشتكي GetX.
            final busy = controller.loading.value;
            final uid = controller.ownerUserId;
            return IconButton(
              tooltip: 'achievement_stats_title'.tr,
              icon: const Icon(Icons.insights_outlined),
              onPressed: uid.isEmpty || busy
                  ? null
                  : () async {
                      await Get.toNamed(
                        AppRoutes.achievementStats,
                        arguments: AchievementStatsArgs(ownerUserId: uid),
                      );
                      await controller.loadAchievements();
                    },
            );
          }),
        ],
      ),
      floatingActionButton: Obx(() {
        final busy = controller.loading.value;
        if (!controller.canMutate || controller.ownerUserId.isEmpty) {
          return const SizedBox.shrink();
        }
        final uid = controller.ownerUserId;
        final mutate = controller.canMutate;
        return FloatingActionButton.extended(
          onPressed: busy
              ? null
              : () async {
                  final changed = await Get.toNamed(
                    AppRoutes.achievementForm,
                    arguments: AchievementFormArgs(
                      ownerUserId: uid,
                      canMutate: mutate,
                    ),
                  );
                  if (changed == true) await controller.loadAchievements();
                },
          icon: const Icon(Icons.add_rounded),
          label: Text('achievement_fab_add'.tr),
        );
      }),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => controller.loading.value
                ? LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: scheme.surfaceContainerHighest,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Obx(() {
              final busy = controller.loading.value;
              final list = controller.achievements;
              final empty = list.isEmpty;

              if (empty && busy) {
                return Center(
                  child: Text(
                    'splash_loading'.tr,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                );
              }

              if (empty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.emoji_events_outlined,
                          size: 56, color: scheme.outline),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'achievement_empty_title'.tr,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'achievement_empty_hint'.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding:
                    AppSpacing.pagePadding(context).copyWith(top: 8, bottom: 100),
                itemCount: list.length,
                addAutomaticKeepAlives: false,
                addRepaintBoundaries: true,
                itemBuilder: (context, i) {
                  final a = list[i];
                  return AchievementCard(
                    item: a,
                    animationIndex: i,
                    canMutate: controller.canMutate,
                    onEdit: () async {
                      final changed = await Get.toNamed(
                        AppRoutes.achievementForm,
                        arguments: AchievementFormArgs(
                          ownerUserId: controller.ownerUserId,
                          canMutate: controller.canMutate,
                          existing: a,
                        ),
                      );
                      if (changed == true) await controller.loadAchievements();
                    },
                    onDelete: () => _confirmDelete(context, a.id, a.title),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String title,
  ) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('achievement_delete_title'.tr),
        content: Text('achievement_delete_message'.trParams({'title': title})),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common_cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('achievement_action_delete'.tr),
          ),
        ],
      ),
    );
    if (ok == true) await controller.deleteById(id);
  }
}
