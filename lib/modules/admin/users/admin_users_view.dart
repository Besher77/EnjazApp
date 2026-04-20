import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/admin/users/admin_users_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// قائمة الطلاب والمعلمين — بطاقات مع إجراءات المشرف.
class AdminUsersView extends GetView<AdminUsersController> {
  const AdminUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('admin_users_title'.tr),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.users.isEmpty) {
          return Center(
            child: Text(
              'admin_users_empty'.tr,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          );
        }
        return ListView.builder(
          padding: AppSpacing.pagePadding(context),
          itemCount: controller.users.length,
          itemBuilder: (context, i) {
            final u = controller.users[i];
            final isStudent = u.role == UserRole.student;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Material(
                elevation: 0,
                color: scheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                scheme.primaryContainer.withValues(alpha: 0.8),
                            child: Text(
                              u.fullName.isNotEmpty
                                  ? u.fullName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u.fullName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  u.email,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          _roleChip(context, u.role),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (isStudent)
                            OutlinedButton.icon(
                              onPressed: () =>
                                  controller.openStudentAchievements(u),
                              icon: const Icon(Icons.visibility_outlined, size: 18),
                              label: Text('admin_user_view_achievements'.tr),
                            ),
                          IconButton.filledTonal(
                            onPressed: () => controller.promptEdit(u),
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'admin_user_edit'.tr,
                          ),
                          IconButton(
                            onPressed: () => controller.promptDelete(u),
                            icon: Icon(Icons.delete_outline, color: scheme.error),
                            tooltip: 'achievement_action_delete'.tr,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _roleChip(BuildContext context, UserRole role) {
    final scheme = Theme.of(context).colorScheme;
    final label = role == UserRole.student
        ? 'role_student'.tr
        : 'role_teacher'.tr;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSecondaryContainer,
            ),
      ),
    );
  }
}
