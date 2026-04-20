import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:enjaz_app/widgets/branding/app_logo.dart';
import 'package:enjaz_app/widgets/layout/auth_language_switch.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Chooses login vs role home after reading persisted session.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    final auth = Get.find<AuthController>();
    await auth.sessionHydrated;
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final u = auth.user.value;
    if (u == null) {
      Get.offAllNamed(AppRoutes.login);
    } else {
      final fb = FirebaseAuth.instance.currentUser;
      if (fb != null && !fb.emailVerified) {
        Get.offAllNamed(AppRoutes.verifyEmail);
      } else {
        auth.goToRoleHome(u.role);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.96, end: 1.04).animate(
                      CurvedAnimation(
                        parent: _controller,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: const AppLogo(height: 100, borderRadius: 24),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'app_title'.tr,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'splash_loading'.tr,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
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
