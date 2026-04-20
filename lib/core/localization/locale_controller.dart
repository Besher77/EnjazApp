import 'package:enjaz_app/core/constants/storage_keys.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Persists and exposes [Locale] for EN / AR (RTL handled by Flutter).
class LocaleController extends GetxController {
  LocaleController() {
    final code = GetStorage().read<String>(StorageKeys.localeCode);
    if (code == 'ar') {
      locale.value = const Locale('ar', 'SA');
    } else {
      locale.value = const Locale('en', 'US');
    }
  }

  final Rx<Locale> locale = const Locale('en', 'US').obs;

  bool get isArabic => locale.value.languageCode == 'ar';

  void setEnglish() => _apply(const Locale('en', 'US'));

  void setArabic() => _apply(const Locale('ar', 'SA'));

  void _apply(Locale next) {
    locale.value = next;
    Get.updateLocale(next);
    GetStorage().write(
      StorageKeys.localeCode,
      next.languageCode == 'ar' ? 'ar' : 'en',
    );
  }
}
