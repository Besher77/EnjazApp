import 'package:enjaz_app/modules/achievements/controller/achievement_stats_controller.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:get/get.dart';

class AchievementStatsBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments as AchievementStatsArgs;
    Get.lazyPut(
      () => AchievementStatsController(ownerUserId: args.ownerUserId),
      fenix: true,
    );
  }
}
