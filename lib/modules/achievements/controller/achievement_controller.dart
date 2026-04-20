import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/data/achievement_repository.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/classes/class_access_guard.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:get/get.dart';

/// List + delete + refresh for one owner user (Firestore).
class AchievementController extends GetxController {
  final AchievementRepository _repo = Get.find<AchievementRepository>();

  String ownerUserId = '';
  bool canMutate = false;
  var _rejected = false;

  final RxList<AchievementModel> achievements = <AchievementModel>[].obs;

  /// تحميل أولي أو تحديث القائمة — يُستخدم شريط ترفيع بدل حجب الصفحة بالكامل.
  final RxBool loading = false.obs;

  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    loading.value = true;
    try {
      final args = Get.arguments as AchievementScreenArgs;
      final auth = Get.find<AuthController>();
      final me = auth.user.value;

      if (me == null) {
        _rejected = true;
        Get.offAllNamed(AppRoutes.login);
        return;
      }

      if (me.role == UserRole.student) {
        if (args.ownerUserId != me.id) {
          _rejected = true;
          Get.offAllNamed(AppRoutes.studentDashboard);
          return;
        }
        ownerUserId = args.ownerUserId;
        canMutate = args.canMutate;
      } else if (me.role == UserRole.teacher) {
        if (args.ownerUserId == me.id) {
          ownerUserId = args.ownerUserId;
          canMutate = false;
        } else {
          final ok = await ClassAccessGuard.teacherCanViewStudent(
            me.id,
            args.ownerUserId,
            teacher: me,
          );
          if (!ok) {
            _rejected = true;
            Get.snackbar('achievement_list_title'.tr, 'teacher_cannot_view_student'.tr);
            Get.offAllNamed(AppRoutes.teacherDashboard);
            return;
          }
          ownerUserId = args.ownerUserId;
          canMutate = false;
        }
      } else if (me.role == UserRole.admin) {
        ownerUserId = args.ownerUserId;
        canMutate = args.canMutate;
      } else {
        _rejected = true;
        Get.back();
        return;
      }

      achievements.assignAll(await _repo.getAllForUser(ownerUserId));
    } catch (e) {
      Get.snackbar('achievement_list_title'.tr, 'auth_error_generic'.tr);
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadAchievements() async {
    if (_rejected || ownerUserId.isEmpty) return;
    loading.value = true;
    try {
      achievements.assignAll(await _repo.getAllForUser(ownerUserId));
    } catch (e) {
      Get.snackbar('achievement_list_title'.tr, 'auth_error_generic'.tr);
    } finally {
      loading.value = false;
    }
  }

  Future<void> deleteById(String id) async {
    if (!canMutate) return;
    try {
      await _repo.delete(ownerUserId, id);
      await loadAchievements();
    } catch (e) {
      Get.snackbar('achievement_list_title'.tr, 'auth_error_generic'.tr);
    }
  }
}
