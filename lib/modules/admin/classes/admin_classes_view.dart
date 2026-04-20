import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/admin/classes/admin_class_students_args.dart';
import 'package:enjaz_app/modules/admin/classes/admin_classes_controller.dart';
import 'package:enjaz_app/modules/classes/model/class_room_model.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// قائمة الصفوف مع إضافة / تعديل / حذف.
class AdminClassesView extends GetView<AdminClassesController> {
  const AdminClassesView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('admin_classes_title'.tr),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context, null),
        icon: const Icon(Icons.add_rounded),
        label: Text('admin_class_add'.tr),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.classes.isEmpty) {
          return Center(
            child: Text(
              'admin_classes_empty'.tr,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          );
        }
        return ListView.builder(
          padding: AppSpacing.pagePadding(context),
          itemCount: controller.classes.length,
          itemBuilder: (context, i) {
            final c = controller.classes[i];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: c.description != null && c.description!.isNotEmpty
                    ? Text(c.description!)
                    : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.people_outline),
                      onPressed: () => Get.toNamed(
                        AppRoutes.adminClassStudents,
                        arguments: AdminClassStudentsArgs(
                          classId: c.id,
                          className: c.name,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showForm(context, c),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: scheme.error),
                      onPressed: () => _confirmDelete(context, c),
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

  Future<void> _showForm(BuildContext context, ClassRoomModel? existing) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text(
          existing == null ? 'admin_class_add'.tr : 'admin_class_edit'.tr,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: 'admin_class_name'.tr),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: InputDecoration(
                labelText: 'admin_class_description'.tr,
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('common_cancel'.tr)),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('common_save'.tr),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      if (existing == null) {
        await controller.createClass(nameCtrl.text, descCtrl.text.trim().isEmpty ? null : descCtrl.text);
      } else {
        await controller.updateClass(
          ClassRoomModel(
            id: existing.id,
            name: nameCtrl.text.trim(),
            description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, ClassRoomModel c) async {
    final scheme = Theme.of(context).colorScheme;
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('admin_class_delete_title'.tr),
        content: Text('admin_class_delete_message'.trParams({'name': c.name})),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('common_cancel'.tr)),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            child: Text('achievement_action_delete'.tr),
          ),
        ],
      ),
    );
    if (ok == true) await controller.deleteClass(c);
  }
}
