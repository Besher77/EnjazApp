import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Protects routes that require an authenticated session.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (auth.user.value == null) {
      return const RouteSettings(name: AppRoutes.login);
    }
    final fb = FirebaseAuth.instance.currentUser;
    if (fb == null) {
      return const RouteSettings(name: AppRoutes.login);
    }
    final toVerifyRoute = route == AppRoutes.verifyEmail;
    if (!fb.emailVerified) {
      if (toVerifyRoute) return null;
      return const RouteSettings(name: AppRoutes.verifyEmail);
    }
    if (toVerifyRoute) {
      final u = auth.user.value!;
      return RouteSettings(name: _homeForRole(u.role));
    }
    return null;
  }

  String _homeForRole(UserRole role) => switch (role) {
        UserRole.student => AppRoutes.studentDashboard,
        UserRole.teacher => AppRoutes.teacherDashboard,
        UserRole.admin => AppRoutes.adminDashboard,
      };
}
