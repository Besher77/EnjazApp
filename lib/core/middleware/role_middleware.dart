import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Restricts a route to specific [UserRole]s (after [AuthMiddleware]).
class RoleMiddleware extends GetMiddleware {
  RoleMiddleware(this.allowed);

  final Set<UserRole> allowed;

  @override
  RouteSettings? redirect(String? route) {
    final user = Get.find<AuthController>().user.value;
    if (user == null) {
      return const RouteSettings(name: AppRoutes.login);
    }
    if (!allowed.contains(user.role)) {
      switch (user.role) {
        case UserRole.student:
          return const RouteSettings(name: AppRoutes.studentDashboard);
        case UserRole.teacher:
          return const RouteSettings(name: AppRoutes.teacherDashboard);
        case UserRole.admin:
          return const RouteSettings(name: AppRoutes.adminDashboard);
      }
    }
    return null;
  }
}
