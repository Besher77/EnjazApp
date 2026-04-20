import 'package:enjaz_app/core/middleware/auth_middleware.dart';
import 'package:enjaz_app/core/middleware/guest_middleware.dart';
import 'package:enjaz_app/core/middleware/role_middleware.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/bindings/achievement_form_binding.dart';
import 'package:enjaz_app/modules/achievements/bindings/achievement_list_binding.dart';
import 'package:enjaz_app/modules/achievements/bindings/achievement_stats_binding.dart';
import 'package:enjaz_app/modules/achievements/view/achievement_editor_view.dart';
import 'package:enjaz_app/modules/achievements/view/achievement_stats_view.dart';
import 'package:enjaz_app/modules/achievements/view/achievements_list_view.dart';
import 'package:enjaz_app/modules/admin/bindings/admin_dashboard_binding.dart';
import 'package:enjaz_app/modules/admin/classes/admin_class_students_binding.dart';
import 'package:enjaz_app/modules/admin/classes/admin_class_students_view.dart';
import 'package:enjaz_app/modules/admin/classes/admin_classes_binding.dart';
import 'package:enjaz_app/modules/admin/classes/admin_classes_view.dart';
import 'package:enjaz_app/modules/admin/users/admin_users_binding.dart';
import 'package:enjaz_app/modules/admin/users/admin_users_view.dart';
import 'package:enjaz_app/modules/admin/views/admin_dashboard_view.dart';
import 'package:enjaz_app/modules/auth/bindings/login_binding.dart';
import 'package:enjaz_app/modules/auth/bindings/register_binding.dart';
import 'package:enjaz_app/modules/auth/bindings/verify_email_binding.dart';
import 'package:enjaz_app/modules/auth/views/login_view.dart';
import 'package:enjaz_app/modules/auth/views/register_view.dart';
import 'package:enjaz_app/modules/auth/views/verify_email_view.dart';
import 'package:enjaz_app/modules/settings/bindings/settings_binding.dart';
import 'package:enjaz_app/modules/settings/views/settings_view.dart';
import 'package:enjaz_app/modules/splash/views/splash_view.dart';
import 'package:enjaz_app/modules/student/bindings/student_dashboard_binding.dart';
import 'package:enjaz_app/modules/student/views/student_dashboard_view.dart';
import 'package:enjaz_app/modules/teacher/bindings/teacher_dashboard_binding.dart';
import 'package:enjaz_app/modules/teacher/views/teacher_dashboard_view.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

/// Central route table for GetX.
abstract final class AppPages {
  static final Set<UserRole> _studentAdmin = {
    UserRole.student,
    UserRole.admin,
  };

  static final Set<UserRole> _studentAdminTeacher = {
    UserRole.student,
    UserRole.admin,
    UserRole.teacher,
  };

  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<SplashView>(
      name: AppRoutes.splash,
      page: SplashView.new,
    ),
    GetPage<LoginView>(
      name: AppRoutes.login,
      page: LoginView.new,
      binding: LoginBinding(),
      middlewares: [GuestMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage<RegisterView>(
      name: AppRoutes.register,
      page: RegisterView.new,
      binding: RegisterBinding(),
      middlewares: [GuestMiddleware()],
      transition: Transition.rightToLeft,
    ),
    GetPage<VerifyEmailView>(
      name: AppRoutes.verifyEmail,
      page: VerifyEmailView.new,
      binding: VerifyEmailBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage<StudentDashboardView>(
      name: AppRoutes.studentDashboard,
      page: StudentDashboardView.new,
      binding: StudentDashboardBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage<TeacherDashboardView>(
      name: AppRoutes.teacherDashboard,
      page: TeacherDashboardView.new,
      binding: TeacherDashboardBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage<AdminDashboardView>(
      name: AppRoutes.adminDashboard,
      page: AdminDashboardView.new,
      binding: AdminDashboardBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage<AchievementsListView>(
      name: AppRoutes.achievementsList,
      page: AchievementsListView.new,
      binding: AchievementListBinding(),
      middlewares: [
        AuthMiddleware(),
        RoleMiddleware(_studentAdminTeacher),
      ],
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage<AchievementEditorView>(
      name: AppRoutes.achievementForm,
      page: AchievementEditorView.new,
      binding: AchievementFormBinding(),
      middlewares: [
        AuthMiddleware(),
        RoleMiddleware(_studentAdmin),
      ],
      transition: Transition.downToUp,
    ),
    GetPage<AchievementStatsView>(
      name: AppRoutes.achievementStats,
      page: AchievementStatsView.new,
      binding: AchievementStatsBinding(),
      middlewares: [
        AuthMiddleware(),
        RoleMiddleware(_studentAdminTeacher),
      ],
      transition: Transition.fadeIn,
    ),
    GetPage<AdminUsersView>(
      name: AppRoutes.adminUsers,
      page: AdminUsersView.new,
      binding: AdminUsersBinding(),
      middlewares: [
        AuthMiddleware(),
        RoleMiddleware({UserRole.admin}),
      ],
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage<AdminClassesView>(
      name: AppRoutes.adminClasses,
      page: AdminClassesView.new,
      binding: AdminClassesBinding(),
      middlewares: [
        AuthMiddleware(),
        RoleMiddleware({UserRole.admin}),
      ],
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage<AdminClassStudentsView>(
      name: AppRoutes.adminClassStudents,
      page: AdminClassStudentsView.new,
      binding: AdminClassStudentsBinding(),
      middlewares: [
        AuthMiddleware(),
        RoleMiddleware({UserRole.admin}),
      ],
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage<SettingsView>(
      name: AppRoutes.settings,
      page: SettingsView.new,
      binding: SettingsBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.downToUp,
    ),
  ];
}
