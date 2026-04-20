import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:enjaz_app/modules/classes/data/class_repository.dart';
import 'package:enjaz_app/modules/classes/model/class_room_model.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:get/get.dart';

class TeacherDashboardController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final ClassRepository _classRepo = Get.find<ClassRepository>();

  final Rxn<ClassRoomModel> classroom = Rxn<ClassRoomModel>();
  final RxList<UserModel> students = <UserModel>[].obs;
  final RxList<ClassRoomModel> allClasses = <ClassRoomModel>[].obs;
  final RxBool loading = false.obs;
  final RxBool classesLoading = false.obs;
  final Rxn<String> pickClassId = Rxn<String>();

  @override
  void onInit() {
    super.onInit();
    loadMeta();
    loadRoster();
  }

  Future<void> loadMeta() async {
    classesLoading.value = true;
    try {
      allClasses.assignAll(await _classRepo.fetchAll());
    } finally {
      classesLoading.value = false;
    }
  }

  Future<void> loadRoster() async {
    final me = Get.find<AuthController>().user.value;
    if (me?.role != UserRole.teacher) return;

    loading.value = true;
    try {
      final cid = me!.classId;
      if (cid == null || cid.isEmpty) {
        classroom.value = null;
        students.clear();
        pickClassId.value = null;
        return;
      }
      classroom.value = await _classRepo.fetchById(cid);
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.users)
          .where('role', isEqualTo: UserRole.student.name)
          .where('classId', isEqualTo: cid)
          .get();
      students.assignAll(
        snap.docs.map(UserModel.fromFirestore).toList()
          ..sort((a, b) => a.fullName.compareTo(b.fullName)),
      );
      pickClassId.value = cid;
    } finally {
      loading.value = false;
    }
  }

  Future<void> saveMyClass() async {
    final me = Get.find<AuthController>().user.value;
    final id = pickClassId.value;
    if (me?.role != UserRole.teacher || id == null || id.isEmpty) {
      Get.snackbar('dashboard_teacher_title'.tr, 'validation_class_required_teacher'.tr);
      return;
    }
    loading.value = true;
    try {
      await _authRepo.setUserClassId(me!.id, id);
      await Get.find<AuthController>().refreshSession();
      await loadRoster();
    } finally {
      loading.value = false;
    }
  }

  void openStudentAchievements(UserModel student) {
    Get.toNamed(
      AppRoutes.achievementsList,
      arguments: AchievementScreenArgs(
        ownerUserId: student.id,
        canMutate: false,
        studentDisplayName: student.fullName,
      ),
    );
  }
}
