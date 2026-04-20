import 'dart:async';

import 'package:enjaz_app/core/utils/show_top_snackbar.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

/// شاشة التحقق من البريد — إعادة إرسال وتحديث الحالة بعد النقر على الرابط.
class VerifyEmailController extends GetxController {
  final AuthRepository _repository = Get.find<AuthRepository>();
  final AuthController _auth = Get.find<AuthController>();

  final RxBool checking = false.obs;
  final RxInt resendCooldown = 0.obs;
  Timer? _cooldownTimer;

  String get email =>
      FirebaseAuth.instance.currentUser?.email?.trim() ?? '';

  @override
  void onReady() {
    super.onReady();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _redirectIfAlreadyVerified();
    });
  }

  void _redirectIfAlreadyVerified() {
    if (FirebaseAuth.instance.currentUser?.emailVerified == true) {
      final u = _auth.user.value;
      if (u != null) {
        _auth.goToRoleHome(u.role);
      }
    }
  }

  Future<void> refreshAndContinue() async {
    checking.value = true;
    try {
      final err = await _repository.reloadCurrentUser();
      if (err != null) {
        showTopSnackbar('auth_verify_title'.tr, err.tr);
        return;
      }
      final verified =
          FirebaseAuth.instance.currentUser?.emailVerified == true;
      if (!verified) {
        showTopSnackbar(
          'auth_verify_title'.tr,
          'auth_verify_still_pending'.tr,
        );
        return;
      }
      await _auth.refreshSession();
      final u = _auth.user.value;
      if (u == null) {
        showTopSnackbar('auth_verify_title'.tr, 'auth_profile_missing'.tr);
        return;
      }
      showTopSnackbar('auth_verify_title'.tr, 'auth_verify_confirmed'.tr);
      _auth.goToRoleHome(u.role);
    } finally {
      checking.value = false;
    }
  }

  Future<void> resend() async {
    if (resendCooldown.value > 0) return;
    final err = await _repository.sendVerificationEmail();
    if (err != null) {
      showTopSnackbar('auth_verify_title'.tr, err.tr);
      return;
    }
    showTopSnackbar('auth_verify_title'.tr, 'auth_verify_resent'.tr);
    _beginCooldown(60);
  }

  void _beginCooldown(int seconds) {
    _cooldownTimer?.cancel();
    resendCooldown.value = seconds;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (resendCooldown.value <= 1) {
        t.cancel();
        resendCooldown.value = 0;
      } else {
        resendCooldown.value = resendCooldown.value - 1;
      }
    });
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    super.onClose();
  }
}
