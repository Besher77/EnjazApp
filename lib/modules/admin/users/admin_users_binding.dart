import 'package:enjaz_app/modules/admin/users/admin_users_controller.dart';
import 'package:get/get.dart';

class AdminUsersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(AdminUsersController.new);
  }
}
