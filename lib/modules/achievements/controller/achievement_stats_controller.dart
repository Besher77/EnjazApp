import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/data/achievement_repository.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_type.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/classes/class_access_guard.dart';
import 'package:get/get.dart';

/// Aggregates achievement data for charts (Firestore).
class AchievementStatsController extends GetxController {
  AchievementStatsController({required this.ownerUserId});

  final String ownerUserId;

  final AchievementRepository _repo = Get.find<AchievementRepository>();

  final RxList<AchievementModel> items = <AchievementModel>[].obs;
  final RxBool loading = false.obs;

  var _invalidAccess = false;

  @override
  void onReady() {
    super.onReady();
    _initAccess();
  }

  Future<void> _initAccess() async {
    final auth = Get.find<AuthController>();
    final me = auth.user.value;
    if (me == null) {
      _invalidAccess = true;
      Get.back();
      return;
    }
    if (me.role == UserRole.student && me.id != ownerUserId) {
      _invalidAccess = true;
      Get.back();
      return;
    }
    if (me.role == UserRole.teacher) {
      if (me.id != ownerUserId) {
        final ok = await ClassAccessGuard.teacherCanViewStudent(
          me.id,
          ownerUserId,
          teacher: me,
        );
        if (!ok) {
          _invalidAccess = true;
          Get.snackbar('achievement_stats_title'.tr, 'teacher_cannot_view_student'.tr);
          Get.back();
          return;
        }
      }
    }
    if (!_invalidAccess) await load();
  }

  Future<void> load() async {
    if (_invalidAccess) return;
    loading.value = true;
    try {
      items.assignAll(await _repo.getAllForUser(ownerUserId));
    } catch (e) {
      Get.snackbar('achievement_stats_title'.tr, 'auth_error_generic'.tr);
    } finally {
      loading.value = false;
    }
  }

  int get totalCount => items.length;

  Map<AchievementType, int> countsByType() {
    final map = <AchievementType, int>{
      for (final t in AchievementType.values) t: 0,
    };
    for (final a in items) {
      map[a.type] = (map[a.type] ?? 0) + 1;
    }
    map.removeWhere((_, v) => v == 0);
    return map;
  }

  Map<String, int> countsByMonth({int trailingMonths = 6}) {
    final now = DateTime.now();
    final result = <String, int>{};
    for (var i = trailingMonths - 1; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final key =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';
      result[key] = 0;
    }
    for (final a in items) {
      final key =
          '${a.date.year.toString().padLeft(4, '0')}-${a.date.month.toString().padLeft(2, '0')}';
      if (result.containsKey(key)) {
        result[key] = (result[key] ?? 0) + 1;
      }
    }
    return result;
  }
}
