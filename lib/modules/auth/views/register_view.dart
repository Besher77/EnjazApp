import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/controllers/register_controller.dart';
import 'package:enjaz_app/widgets/buttons/primary_button.dart';
import 'package:enjaz_app/widgets/branding/app_logo.dart';
import 'package:enjaz_app/widgets/cards/gradient_hero_card.dart';
import 'package:enjaz_app/widgets/inputs/app_text_field.dart';
import 'package:enjaz_app/widgets/layout/auth_language_switch.dart';
import 'package:enjaz_app/widgets/layout/responsive_centered.dart';
import 'package:enjaz_app/widgets/selection/role_toggle_row.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Registration screen (MVC **View**).
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('auth_register'.tr),
        actions: const [AuthLanguageSwitch()],
      ),
      body: SafeArea(
        child: ResponsiveCentered(
          child: SingleChildScrollView(
            padding: AppSpacing.pagePadding(context),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GradientHeroCard(
                    title: 'auth_select_role'.tr,
                    subtitle: 'auth_register'.tr,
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
                  const SizedBox(height: AppSpacing.md),
                  Obx(
                    () => RoleToggleRow(
                      value: controller.selectedRole.value,
                      onChanged: (r) {
                        controller.selectedRole.value = r;
                        if (r != UserRole.teacher && r != UserRole.student) {
                          controller.selectedClassId.value = null;
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: controller.nameCtrl,
                    label: 'auth_full_name'.tr,
                    validator: (v) {
                      final e = controller.validateName(v);
                      return e?.tr;
                    },
                    prefixIcon: Icons.badge_outlined,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.sm),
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
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: controller.nationalIdCtrl,
                    label: 'auth_national_id'.tr,
                    prefixIcon: Icons.perm_identity_outlined,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: controller.dobDisplayCtrl,
                    label: 'auth_dob'.tr,
                    readOnly: true,
                    onTap: () => controller.pickDob(context),
                    validator: (_) {
                      final e =
                          controller.validateDob(controller.dob.value);
                      return e?.tr;
                    },
                    prefixIcon: Icons.cake_outlined,
                  ),
                  Obx(() {
                    final role = controller.selectedRole.value;
                    if (role != UserRole.teacher && role != UserRole.student) {
                      return const SizedBox.shrink();
                    }
                    if (controller.classesLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.md),
                        child: LinearProgressIndicator(),
                      );
                    }
                    if (controller.classes.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Text(
                          'auth_classes_empty'.tr,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: DropdownButtonFormField<String?>(
                        initialValue: controller.selectedClassId.value,
                        decoration: InputDecoration(
                          labelText: role == UserRole.teacher
                              ? 'auth_class_teacher'.tr
                              : 'auth_class_student_optional'.tr,
                          prefixIcon: const Icon(Icons.class_outlined),
                        ),
                        items: [
                          if (role == UserRole.student)
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text('auth_class_none'.tr),
                            ),
                          ...controller.classes.map(
                            (c) => DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          ),
                        ],
                        onChanged: (v) => controller.selectedClassId.value = v,
                        validator: role == UserRole.teacher
                            ? (_) => controller.validateTeacherClass()?.tr
                            : null,
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                  Obx(
                    () => PrimaryButton(
                      label: 'auth_register'.tr,
                      loading: controller.loading.value,
                      onPressed: controller.submit,
                      icon: Icons.person_add_alt_1_outlined,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'auth_have_account'.tr,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text('auth_login'.tr),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
