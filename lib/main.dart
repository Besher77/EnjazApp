import 'package:enjaz_app/core/bindings/initial_binding.dart';
import 'package:enjaz_app/core/localization/app_translations.dart';
import 'package:enjaz_app/core/localization/locale_controller.dart';
import 'package:enjaz_app/core/theme/app_theme.dart';
import 'package:enjaz_app/core/theme/theme_controller.dart';
import 'package:enjaz_app/firebase_options.dart';
import 'package:enjaz_app/routes/app_pages.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();

  InitialBinding().dependencies();

  final locale = Get.find<LocaleController>();
  Get.updateLocale(locale.locale.value);

  runApp(const EnjazApp());
}


class EnjazApp extends StatelessWidget {
  const EnjazApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final locale = Get.find<LocaleController>();

    return Obx(
      () => GetMaterialApp(
        title: 'app_title'.tr,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: theme.themeMode,
        translations: AppTranslations(),
        locale: locale.locale.value,
        fallbackLocale: const Locale('ar', 'SA'),
        supportedLocales: const [
          Locale('en', 'US'),
          Locale('ar', 'SA'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
      ),
    );
  }
}
