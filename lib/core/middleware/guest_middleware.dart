import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Redirects authenticated users away from login / register.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    final u = auth.user.value;
    if (u == null) return null;

    final fb = FirebaseAuth.instance.currentUser;
    if (fb != null && !fb.emailVerified) {
      return const RouteSettings(name: AppRoutes.verifyEmail);
    }

    final String home = switch (u.role) {
      UserRole.student => AppRoutes.studentDashboard,
      UserRole.teacher => AppRoutes.teacherDashboard,
      UserRole.admin => AppRoutes.adminDashboard,
    };
    return RouteSettings(name: home);
  }
}
