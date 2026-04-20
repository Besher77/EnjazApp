import 'package:enjaz_app/modules/achievements/data/achievement_repository.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_level.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:get/get.dart';

class StudentDashboardController extends GetxController {
  final AchievementRepository _repo = Get.find<AchievementRepository>();

  final RxList<AchievementModel> achievements = <AchievementModel>[].obs;
  final RxBool loading = true.obs;

  String? get _uid => Get.find<AuthController>().user.value?.id;

  int get totalCount => achievements.length;

  int countLevel(AchievementLevel level) =>
      achievements.where((a) => a.level == level).length;

  /// ثانوي: المرحلة الثانوية + الجامعي في نفس البطاقة كما في الواجهة المرجعية.
  int get secondaryStageCount => achievements
      .where(
        (a) =>
            a.level == AchievementLevel.high ||
            a.level == AchievementLevel.university,
      )
      .length;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final id = _uid;
    if (id == null) {
      loading.value = false;
      return;
    }
    loading.value = true;
    try {
      achievements.assignAll(await _repo.getAllForUser(id));
    } catch (_) {
      achievements.clear();
    } finally {
      loading.value = false;
    }
  }

  Future<void> deleteAchievement(AchievementModel item) async {
    final id = _uid;
    if (id == null) return;
    try {
      await _repo.delete(id, item.id);
      await load();
    } catch (_) {
      Get.snackbar('achievement_list_title'.tr, 'auth_error_generic'.tr);
    }
  }
}
