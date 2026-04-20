import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// إدارة المستخدمين (طلاب + معلمين) من Firestore — لوحة المشرف.
class AdminUsersController extends GetxController {
  final RxList<UserModel> users = <UserModel>[].obs;
  final RxBool loading = false.obs;

  Future<void> load() async {
    loading.value = true;
    try {
      final snap =
          await FirebaseFirestore.instance.collection(FirestorePaths.users).get();
      final list = snap.docs
          .map(UserModel.fromFirestore)
          .where(
            (u) =>
                u.role == UserRole.student || u.role == UserRole.teacher,
          )
          .toList();
      list.sort((a, b) => a.fullName.compareTo(b.fullName));
      users.assignAll(list);
    } finally {
      loading.value = false;
    }
  }

  Future<void> updateDisplayName(UserModel u, String newName) async {
    await FirebaseFirestore.instance
        .collection(FirestorePaths.users)
        .doc(u.id)
        .update({'fullName': newName.trim()});
    await load();
  }

  /// يحذف مستند المستخدم من Firestore فقط (يتبع الحساب في Auth يدوياً من الكونسول عند الحاجة).
  Future<void> deleteUserProfile(UserModel u) async {
    await FirebaseFirestore.instance
        .collection(FirestorePaths.users)
        .doc(u.id)
        .delete();
    await load();
  }

  void openStudentAchievements(UserModel u) {
    if (u.role != UserRole.student) {
      Get.snackbar('admin_users_title'.tr, 'admin_only_student_achievements'.tr);
      return;
    }
    Get.toNamed(
      AppRoutes.achievementsList,
      arguments: AchievementScreenArgs(
        ownerUserId: u.id,
        canMutate: true,
        studentDisplayName: u.fullName,
      ),
    );
  }

  Future<void> promptEdit(UserModel u) async {
    final ctrl = TextEditingController(text: u.fullName);
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('admin_user_edit_title'.tr),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: 'auth_full_name'.tr),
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
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await updateDisplayName(u, ctrl.text);
    }
  }

  Future<void> promptDelete(UserModel u) async {
    final scheme = Get.theme.colorScheme;
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('admin_user_delete_title'.tr),
        content: Text('admin_user_delete_message'.trParams({'name': u.fullName})),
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
    if (ok == true) await deleteUserProfile(u);
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }
}
