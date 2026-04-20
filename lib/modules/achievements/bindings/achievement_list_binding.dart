import 'package:enjaz_app/modules/achievements/controller/achievement_controller.dart';
import 'package:get/get.dart';

class AchievementListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(AchievementController.new, fenix: true);
  }
}
