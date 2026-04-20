import 'package:enjaz_app/modules/achievements/controller/achievement_form_controller.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:get/get.dart';

class AchievementFormBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments as AchievementFormArgs;
    Get.lazyPut(
      () => AchievementFormController.fromArgs(args),
      fenix: true,
    );
  }
}
