import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/auth/controllers/login_controller.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:enjaz_app/widgets/buttons/primary_button.dart';
import 'package:enjaz_app/widgets/branding/app_logo.dart';
import 'package:enjaz_app/widgets/cards/gradient_hero_card.dart';
import 'package:enjaz_app/widgets/inputs/app_text_field.dart';
import 'package:enjaz_app/widgets/layout/auth_language_switch.dart';
import 'package:enjaz_app/widgets/layout/responsive_centered.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Login screen (MVC **View**).
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ResponsiveCentered(
              child: SingleChildScrollView(
                padding: AppSpacing.pagePadding(context),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      GradientHeroCard(
                        title: 'app_title'.tr,
                        subtitle: 'auth_login'.tr,
                        leading: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.onPrimary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: AppLogo(
                              height: 56,
                              width: 56,
                              fit: BoxFit.cover,
                              borderRadius: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppTextField(
                        controller: controller.emailCtrl,
                        label: 'auth_email'.tr,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final e = controller.validateEmail(v);
                          return e?.tr;
                        },
                        prefixIcon: Icons.mail_outline,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        controller: controller.passwordCtrl,
                        label: 'auth_password'.tr,
                        obscure: true,
                        validator: (v) {
                          final e = controller.validatePassword(v);
                          return e?.tr;
                        },
                        prefixIcon: Icons.lock_outline,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => controller.submit(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Obx(
                        () => PrimaryButton(
                          label: 'auth_login'.tr,
                          loading: controller.loading.value,
                          onPressed: controller.submit,
                          icon: Icons.login_rounded,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'auth_no_account'.tr,
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                          TextButton(
                            onPressed: () => Get.toNamed(AppRoutes.register),
                            child: Text('auth_register'.tr),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const PositionedDirectional(
              top: 4,
              end: 4,
              child: AuthLanguageSwitch(),
            ),
          ],
        ),
      ),
    );
  }
}
