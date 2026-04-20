import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/teacher/controllers/teacher_dashboard_controller.dart';
import 'package:enjaz_app/widgets/cards/stat_card.dart';
import 'package:enjaz_app/widgets/layout/dashboard_shell.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TeacherDashboardView extends GetView<TeacherDashboardController> {
  const TeacherDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final name = auth.user.value?.fullName ?? '';
    final scheme = Theme.of(context).colorScheme;

    return DashboardShell(
      title: 'dashboard_teacher_title'.tr,
      subtitle: '${'dashboard_welcome'.tr}, $name',
      accent: Theme.of(context).colorScheme.secondary,
      child: Obx(() {
        if (controller.loading.value && controller.classroom.value == null) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ));
        }

        final hasClass = auth.user.value?.classId != null &&
            auth.user.value!.classId!.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!hasClass) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'teacher_pick_class_title'.tr,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'teacher_pick_class_hint'.tr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (controller.classesLoading.value)
                        const LinearProgressIndicator()
                      else if (controller.allClasses.isEmpty)
                        Text(
                          'auth_classes_empty'.tr,
                          style: TextStyle(color: scheme.error),
                        )
                      else
                        DropdownButtonFormField<String?>(
                          initialValue: controller.pickClassId.value,
                          decoration: InputDecoration(
                            labelText: 'auth_class_teacher'.tr,
                            prefixIcon: const Icon(Icons.class_outlined),
                          ),
                          items: controller.allClasses
                              .map(
                                (c) => DropdownMenuItem<String?>(
                                  value: c.id,
                                  child: Text(c.name),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => controller.pickClassId.value = v,
                        ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: controller.saveMyClass,
                        icon: const Icon(Icons.save_outlined),
                        label: Text('teacher_save_class'.tr),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ] else ...[
              Text(
                controller.classroom.value?.name ?? '',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              if (controller.classroom.value?.description != null &&
                  controller.classroom.value!.description!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  controller.classroom.value!.description!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _showChangeClassSheet(context),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                  label: Text('teacher_change_class'.tr),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              StatCard(
                icon: Icons.groups_2_outlined,
                label: 'stat_students'.tr,
                value: '${controller.students.length}',
                tint: scheme.secondary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'teacher_students_heading'.tr,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (controller.loading.value)
                const Center(child: CircularProgressIndicator())
              else if (controller.students.isEmpty)
                Text(
                  'teacher_no_students_in_class'.tr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                )
              else
                ...controller.students.map((UserModel u) => Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            u.fullName.isNotEmpty ? u.fullName[0].toUpperCase() : '?',
                          ),
                        ),
                        title: Text(
                          u.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(u.email),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => controller.openStudentAchievements(u),
                      ),
                    )),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'dashboard_subtitle_teacher'.tr,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        );
      }),
    );
  }

  Future<void> _showChangeClassSheet(BuildContext context) async {
    controller.pickClassId.value =
        Get.find<AuthController>().user.value?.classId;
    if (controller.allClasses.isEmpty) await controller.loadMeta();
    if (!context.mounted) return;
    final scheme = Theme.of(context).colorScheme;
    await Get.bottomSheet<void>(
      SafeArea(
        child: Padding(
          padding: AppSpacing.pagePadding(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'teacher_change_class'.tr,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (controller.classesLoading.value)
                const LinearProgressIndicator()
              else
                DropdownButtonFormField<String?>(
                  initialValue: controller.pickClassId.value ??
                      Get.find<AuthController>().user.value?.classId,
                  decoration: InputDecoration(
                    labelText: 'auth_class_teacher'.tr,
                    prefixIcon: const Icon(Icons.class_outlined),
                  ),
                  items: controller.allClasses
                      .map(
                        (c) => DropdownMenuItem<String?>(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => controller.pickClassId.value = v,
                ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () async {
                  await controller.saveMyClass();
                  Get.back();
                },
                child: Text('teacher_save_class'.tr),
              ),
              TextButton(
                onPressed: Get.back,
                child: Text('common_cancel'.tr),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: scheme.surface,
    );
    await controller.loadMeta();
  }
}
