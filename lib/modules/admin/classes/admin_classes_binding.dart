import 'package:enjaz_app/modules/admin/classes/admin_classes_controller.dart';
import 'package:get/get.dart';

class AdminClassesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(AdminClassesController.new);
  }
}
