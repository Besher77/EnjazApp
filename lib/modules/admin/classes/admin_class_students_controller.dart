import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/modules/admin/classes/admin_class_students_args.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// طلاب صف معيّن — إضافة / إزالة من الصف.
class AdminClassStudentsController extends GetxController {
  late final String classId;
  late final String className;

  final AuthRepository _authRepo = Get.find<AuthRepository>();

  final RxList<UserModel> enrolled = <UserModel>[].obs;
  final RxBool loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final a = Get.arguments as AdminClassStudentsArgs;
    classId = a.classId;
    className = a.className;
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.users)
          .where('role', isEqualTo: UserRole.student.name)
          .where('classId', isEqualTo: classId)
          .get();
      enrolled.assignAll(
        snap.docs.map(UserModel.fromFirestore).toList()
          ..sort((a, b) => a.fullName.compareTo(b.fullName)),
      );
    } finally {
      loading.value = false;
    }
  }

  Future<List<UserModel>> _studentsNotInClass() async {
    final snap = await FirebaseFirestore.instance
        .collection(FirestorePaths.users)
        .where('role', isEqualTo: UserRole.student.name)
        .get();
    return snap.docs
        .map(UserModel.fromFirestore)
        .where((s) => s.classId != classId)
        .toList()
      ..sort((a, b) => a.fullName.compareTo(b.fullName));
  }

  Future<void> pickAndAddStudent() async {
    final candidates = await _studentsNotInClass();
    if (candidates.isEmpty) {
      Get.snackbar('admin_class_students'.tr, 'admin_class_no_students_to_add'.tr);
      return;
    }
    final picked = await Get.dialog<UserModel>(
      AlertDialog(
        title: Text('admin_class_add_student'.tr),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: candidates.length,
            itemBuilder: (context, i) {
              final u = candidates[i];
              return ListTile(
                title: Text(u.fullName),
                subtitle: Text(u.email),
                onTap: () => Get.back(result: u),
              );
            },
          ),
        ),
      ),
    );
    if (picked != null) {
      await _authRepo.setUserClassId(picked.id, classId);
      await load();
    }
  }

  Future<void> removeFromClass(UserModel u) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('admin_class_remove_student_title'.tr),
        content: Text('admin_class_remove_student_msg'.trParams({'name': u.fullName})),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('common_cancel'.tr)),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('common_next'.tr),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _authRepo.setUserClassId(u.id, null);
      await load();
    }
  }

  void openAchievements(UserModel u) {
    Get.toNamed(
      AppRoutes.achievementsList,
      arguments: AchievementScreenArgs(
        ownerUserId: u.id,
        canMutate: true,
        studentDisplayName: u.fullName,
      ),
    );
  }
}
