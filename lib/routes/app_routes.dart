/// Named routes for GetX navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String studentDashboard = '/student/dashboard';
  static const String teacherDashboard = '/teacher/dashboard';
  static const String adminDashboard = '/admin/dashboard';
  static const String settings = '/settings';

  /// Achievements (student: own data; admin: pass [AchievementScreenArgs]).
  static const String achievementsList = '/achievements';
  static const String achievementForm = '/achievements/form';
  static const String achievementStats = '/achievements/stats';

  /// Admin — مستخدمو النظام.
  static const String adminUsers = '/admin/users';

  /// Admin — الصفوف وربط الطلاب.
  static const String adminClasses = '/admin/classes';
  static const String adminClassStudents = '/admin/classes/students';
}