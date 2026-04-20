import 'package:enjaz_app/core/utils/validators.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Login screen logic (MVC **Controller**).
class LoginController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final AuthRepository _repository = Get.find<AuthRepository>();
  final AuthController _auth = Get.find<AuthController>();

  final RxBool loading = false.obs;

  String? validateEmail(String? v) => AppValidators.email(
        v,
        'validation_email_empty',
        'validation_email_invalid',
      );

  String? validatePassword(String? v) => AppValidators.password(
        v,
        'validation_password_empty',
        'validation_password_short',
      );

  Future<void> submit() async {
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;
    loading.value = true;
    try {
      final err = await _repository.login(
        emailCtrl.text,
        passwordCtrl.text,
      );
      if (err != null) {
        Get.snackbar('auth_login'.tr, err.tr);
        return;
      }
      await _auth.refreshSession();
      if (_auth.user.value == null) {
        Get.snackbar('auth_login'.tr, 'auth_profile_missing'.tr);
      }
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
