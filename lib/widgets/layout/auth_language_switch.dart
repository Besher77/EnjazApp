import 'package:enjaz_app/core/localization/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// مفتاح EN / عربي لشاشات تسجيل الدخول والتسجيل (يُحدّث الترجمة فوراً).
class AuthLanguageSwitch extends StatelessWidget {
  const AuthLanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Get.find<LocaleController>();
    final scheme = Theme.of(context).colorScheme;

    return Obx(
      () {
        final ar = locale.isArabic;
        final selected = <String>{ar ? 'ar' : 'en'};
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 4),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment<String>(
                value: 'en',
                label: Text('EN'),
              ),
              ButtonSegment<String>(
                value: 'ar',
                label: Text('عربي'),
              ),
            ],
            selected: selected,
            showSelectedIcon: false,
            onSelectionChanged: (next) {
              if (next.contains('ar')) {
                locale.setArabic();
              } else {
                locale.setEnglish();
              }
            },
            style: SegmentedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              side: BorderSide(color: scheme.outline.withValues(alpha: 0.35)),
            ),
          ),
        );
      },
    );
  }
}
