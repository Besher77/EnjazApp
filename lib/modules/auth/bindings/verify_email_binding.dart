import 'package:enjaz_app/modules/auth/controllers/verify_email_controller.dart';
import 'package:get/get.dart';

class VerifyEmailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VerifyEmailController>(VerifyEmailController.new);
  }
}
