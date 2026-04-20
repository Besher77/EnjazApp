import 'package:enjaz_app/modules/teacher/controllers/teacher_dashboard_controller.dart';
import 'package:get/get.dart';

class TeacherDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TeacherDashboardController>(
      TeacherDashboardController.new,
    );
  }
}
