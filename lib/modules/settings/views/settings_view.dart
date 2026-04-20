import 'package:enjaz_app/core/localization/locale_controller.dart';
import 'package:enjaz_app/core/theme/theme_controller.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/settings/controllers/settings_controller.dart';
import 'package:enjaz_app/widgets/buttons/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final locale = Get.find<LocaleController>();
    final auth = Get.find<AuthController>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('settings_title'.tr),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          Text(
            'settings_theme'.tr,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: theme.isDark.value,
              title: Text(
                theme.isDark.value
                    ? 'settings_theme_dark'.tr
                    : 'settings_theme_light'.tr,
              ),
              secondary: Icon(
                theme.isDark.value
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),
              onChanged: (_) => theme.toggle(),
            ),
          ),
          const Divider(height: 32),
          Text(
            'settings_language'.tr,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('settings_language_en'.tr),
                  trailing: locale.isArabic
                      ? null
                      : Icon(Icons.check, color: scheme.primary),
                  onTap: locale.setEnglish,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('settings_language_ar'.tr),
                  trailing: locale.isArabic
                      ? Icon(Icons.check, color: scheme.primary)
                      : null,
                  onTap: locale.setArabic,
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          PrimaryButton(
            label: 'auth_logout'.tr,
            icon: Icons.logout_rounded,
            onPressed: auth.logout,
          ),
        ],
      ),
    );
  }
}
