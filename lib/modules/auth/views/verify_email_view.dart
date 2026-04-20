import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/core/utils/responsive.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/auth/controllers/verify_email_controller.dart';
import 'package:enjaz_app/widgets/branding/app_logo.dart';
import 'package:enjaz_app/widgets/layout/auth_language_switch.dart';
import 'package:enjaz_app/widgets/buttons/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// يطلب من المستخدم تأكيد البريد قبل متابعة استخدام التطبيق.
class VerifyEmailView extends GetView<VerifyEmailController> {
  const VerifyEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = Get.find<AuthController>();

    final pad = AppSpacing.pagePadding(context);
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final maxW = AppBreakpoint.contentMaxWidth(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('auth_verify_title'.tr),
        actions: const [AuthLanguageSwitch()],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: pad.copyWith(
                bottom: pad.bottom + bottomSafe + 32,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxW.isFinite ? maxW : constraints.maxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                scheme.primaryContainer.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Icon(
                              Icons.mark_email_unread_outlined,
                              size: 56,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'auth_verify_headline'.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        controller.email.isEmpty
                            ? 'auth_verify_no_email'.tr
                            : 'auth_verify_sent_to'.trParams({
                                'email': controller.email,
                              }),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'auth_verify_hint'.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: AppLogo(height: 56, borderRadius: 14),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Obx(
                        () => PrimaryButton(
                          label: 'auth_verify_checked'.tr,
                          loading: controller.checking.value,
                          onPressed: controller.refreshAndContinue,
                          icon: Icons.refresh_rounded,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Obx(
                        () {
                          final s = controller.resendCooldown.value;
                          final label = s > 0
                              ? 'auth_verify_resend_wait'
                                  .trParams({'seconds': '$s'})
                              : 'auth_verify_resend'.tr;
                          return OutlinedButton.icon(
                            onPressed: s > 0 ? null : controller.resend,
                            icon: const Icon(Icons.send_outlined),
                            label: Text(
                              label,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextButton.icon(
                        onPressed: () async {
                          await auth.logout();
                        },
                        icon: const Icon(Icons.logout_rounded),
                        label: Text('auth_verify_change_account'.tr),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
