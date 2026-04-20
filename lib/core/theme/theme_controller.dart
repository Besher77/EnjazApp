import 'package:enjaz_app/core/constants/storage_keys.dart';
import 'package:enjaz_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Persists and exposes theme mode (light / dark).
class ThemeController extends GetxController {
  ThemeController() {
    final stored = GetStorage().read<bool>(StorageKeys.themeDark);
    if (stored != null) {
      isDark.value = stored;
    }
  }

  final RxBool isDark = false.obs;

  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  void toggle() {
    isDark.toggle();
    Get.changeThemeMode(themeMode);
    Get.changeTheme(isDark.value ? AppTheme.dark() : AppTheme.light());
    GetStorage().write(StorageKeys.themeDark, isDark.value);
  }

  void setDark(bool value) {
    if (isDark.value == value) return;
    isDark.value = value;
    Get.changeThemeMode(themeMode);
    Get.changeTheme(isDark.value ? AppTheme.dark() : AppTheme.light());
    GetStorage().write(StorageKeys.themeDark, isDark.value);
  }
}
