import 'package:enjaz_app/modules/admin/classes/admin_class_students_controller.dart';
import 'package:get/get.dart';

class AdminClassStudentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(AdminClassStudentsController.new);
  }
}
