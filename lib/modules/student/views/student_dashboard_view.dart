import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_level.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/student/controllers/student_dashboard_controller.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:enjaz_app/widgets/achievements/achievement_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// لوحة الطالب — «الرئيسية» مع بطاقات إحصائيات الإنجازات وقائمة كما في التصميم المرجعي.
class StudentDashboardView extends GetView<StudentDashboardController> {
  const StudentDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final scheme = Theme.of(context).colorScheme;
    final uid = auth.user.value?.id ?? '';
    final welcomeName =
        auth.user.value?.fullName ?? auth.user.value?.email ?? '';
    final welcomeLine = 'student_welcome_user'.trParams({'name': welcomeName});

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: Text('student_home_title'.tr),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        iconTheme: IconThemeData(color: scheme.onPrimary),
        actions: [
          if (uid.isNotEmpty)
            IconButton(
              tooltip: 'achievement_stats_title'.tr,
              icon: const Icon(Icons.insights_outlined),
              onPressed: () async {
                await Get.toNamed(
                  AppRoutes.achievementStats,
                  arguments: AchievementStatsArgs(ownerUserId: uid),
                );
                await controller.load();
              },
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: uid.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                final changed = await Get.toNamed(
                  AppRoutes.achievementForm,
                  arguments: AchievementFormArgs(
                    ownerUserId: uid,
                    canMutate: true,
                  ),
                );
                if (changed == true) await controller.load();
              },
              icon: Icon(Icons.add_rounded, color: scheme.onPrimary),
              label: Text(
                'achievement_fab_add'.tr,
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: scheme.primary,
            ),
      body: Obx(() {
        if (controller.loading.value) {
          return Center(
            child: CircularProgressIndicator(color: scheme.primary),
          );
        }
        return RefreshIndicator(
          color: scheme.primary,
          onRefresh: controller.load,
          child: ListView(
            padding: AppSpacing.pagePadding(context).copyWith(bottom: 100),
            children: [
              Text(
                welcomeLine,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'student_achievements_subheading'.tr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _MiniStatCard(
                      backgroundColor: scheme.primaryContainer,
                      iconColor: scheme.primary,
                      valueColor: scheme.onPrimaryContainer,
                      labelColor: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                      icon: Icons.star_rounded,
                      value: '${controller.totalCount}',
                      label: 'stat_total_achievements'.tr,
                    ),
                    const SizedBox(width: 10),
                    _MiniStatCard(
                      backgroundColor: scheme.secondaryContainer,
                      iconColor: scheme.secondary,
                      valueColor: scheme.onSecondaryContainer,
                      labelColor: scheme.onSecondaryContainer.withValues(alpha: 0.82),
                      icon: Icons.face_rounded,
                      value: '${controller.countLevel(AchievementLevel.elementary)}',
                      label: 'achievement_level_elementary'.tr,
                    ),
                    const SizedBox(width: 10),
                    _MiniStatCard(
                      backgroundColor: scheme.tertiaryContainer,
                      iconColor: scheme.tertiary,
                      valueColor: scheme.onTertiaryContainer,
                      labelColor: scheme.onTertiaryContainer.withValues(alpha: 0.82),
                      icon: Icons.school_outlined,
                      value: '${controller.countLevel(AchievementLevel.middle)}',
                      label: 'achievement_level_middle'.tr,
                    ),
                    const SizedBox(width: 10),
                    _MiniStatCard(
                      backgroundColor: scheme.surfaceContainerHigh,
                      iconColor: scheme.primary,
                      valueColor: scheme.onSurface,
                      labelColor: scheme.onSurfaceVariant,
                      icon: Icons.menu_book_outlined,
                      value: '${controller.secondaryStageCount}',
                      label: 'achievement_level_high'.tr,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'student_achievements_section'.tr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (controller.achievements.isEmpty)
                _EmptyAchievements(scheme: scheme)
              else
                ...List.generate(controller.achievements.length, (i) {
                  final a = controller.achievements[i];
                  return AchievementCard(
                    item: a,
                    animationIndex: i,
                    canMutate: true,
                    onEdit: () async {
                      final changed = await Get.toNamed(
                        AppRoutes.achievementForm,
                        arguments: AchievementFormArgs(
                          ownerUserId: uid,
                          canMutate: true,
                          existing: a,
                        ),
                      );
                      if (changed == true) await controller.load();
                    },
                    onDelete: () => _confirmDelete(context, a.title, () {
                      controller.deleteAchievement(a);
                    }),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String title,
    VoidCallback onConfirm,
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
    if (ok == true) onConfirm();
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.backgroundColor,
    required this.iconColor,
    required this.icon,
    required this.value,
    required this.label,
    required this.valueColor,
    required this.labelColor,
  });

  final Color backgroundColor;
  final Color iconColor;
  final Color valueColor;
  final Color labelColor;
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(height: 8),
              Text(
                value,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: labelColor,
                      height: 1.2,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyAchievements extends StatelessWidget {
  const _EmptyAchievements({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'achievement_empty_title'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'achievement_empty_portfolio_hint'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
                ),
          ),
        ],
      ),
    );
  }
}
