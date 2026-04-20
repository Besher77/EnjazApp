import 'package:enjaz_app/core/localization/locale_controller.dart';
import 'package:enjaz_app/core/theme/theme_controller.dart';
import 'package:enjaz_app/modules/achievements/data/achievement_repository.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/classes/data/class_repository.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:get/get.dart';

/// App-wide singletons registered before first route.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ThemeController>(ThemeController(), permanent: true);
    Get.put<LocaleController>(LocaleController(), permanent: true);
    Get.put<AuthRepository>(AuthRepository(), permanent: true);
    Get.put<AchievementRepository>(
      AchievementRepository(),
      permanent: true,
    );
    Get.put<ClassRepository>(
      ClassRepository(),
      permanent: true,
    );
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
