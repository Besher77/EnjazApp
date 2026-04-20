import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/admin/classes/admin_class_students_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// طلاب صف معيّن — إضافة وإزالة.
class AdminClassStudentsView extends GetView<AdminClassStudentsController> {
  const AdminClassStudentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(controller.className),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.pickAndAddStudent,
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: Text('admin_class_add_student'.tr),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.enrolled.isEmpty) {
          return Center(
            child: Text(
              'admin_class_students_empty'.tr,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          );
        }
        return ListView.builder(
          padding: AppSpacing.pagePadding(context),
          itemCount: controller.enrolled.length,
          itemBuilder: (context, i) {
            final u = controller.enrolled[i];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                title: Text(u.fullName, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(u.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.emoji_events_outlined),
                      tooltip: 'admin_user_view_achievements'.tr,
                      onPressed: () => controller.openAchievements(u),
                    ),
                    IconButton(
                      icon: Icon(Icons.remove_circle_outline, color: scheme.error),
                      tooltip: 'admin_class_remove_from_class'.tr,
                      onPressed: () => controller.removeFromClass(u),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
