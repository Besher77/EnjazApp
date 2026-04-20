import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:get/get.dart';

/// يتحقق من أن المعلم يرى طلاب صفّه فقط.
abstract final class ClassAccessGuard {
  /// [teacher] اختياري — إن وُجد يُستبعد طلب إضافي لملف المعلم من Firestore.
  static Future<bool> teacherCanViewStudent(
    String teacherUid,
    String studentUid, {
    UserModel? teacher,
  }) async {
    final repo = Get.find<AuthRepository>();
    final UserModel? t =
        teacher ?? await repo.fetchUserProfile(teacherUid);
    final student = await repo.fetchUserProfile(studentUid);
    if (t == null ||
        student == null ||
        t.role != UserRole.teacher ||
        student.role != UserRole.student) {
      return false;
    }
    final tc = t.classId;
    final sc = student.classId;
    if (tc == null || tc.isEmpty || sc == null || sc.isEmpty) return false;
    return tc == sc;
  }
}
