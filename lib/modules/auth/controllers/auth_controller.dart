import 'dart:async';

import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:enjaz_app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/// Global auth session — syncs Firebase Auth with Firestore profile (MVC **Controller**).
class AuthController extends GetxController {
  AuthRepository get _repository => Get.find<AuthRepository>();

  final Rxn<UserModel> user = Rxn<UserModel>();

  /// First auth state + profile sync has finished (splash can proceed).
  final Completer<void> _hydrated = Completer<void>();
  StreamSubscription<User?>? _authSub;
  var _firstHydration = true;

  Future<void> get sessionHydrated => _hydrated.future;

  @override
  void onInit() {
    super.onInit();
    _authSub =
        FirebaseAuth.instance.authStateChanges().listen(_onFirebaseAuth);
    ever<UserModel?>(user, (u) {
      if (u == null) return;
      final route = Get.currentRoute;
      if (route != AppRoutes.login && route != AppRoutes.register) return;
      final fb = FirebaseAuth.instance.currentUser;
      if (fb != null && !fb.emailVerified) {
        Get.offAllNamed(AppRoutes.verifyEmail);
        return;
      }
      goToRoleHome(u.role);
    });
  }

  Future<void> _onFirebaseAuth(User? firebaseUser) async {
    // أول حدث من authStateChanges قد يكون null على الويب قبل استعادة الجلسة؛
    // currentUser يعكس الحالة الفعلية عندها.
    final effective = firebaseUser ?? FirebaseAuth.instance.currentUser;
    try {
      if (effective == null) {
        user.value = null;
      } else {
        final profile = await _repository.fetchUserProfile(effective.uid);
        if (profile == null) {
          await FirebaseAuth.instance.signOut();
          user.value = null;
        } else {
          user.value = profile;
        }
      }
    } finally {
      if (_firstHydration) {
        _firstHydration = false;
        _hydrated.complete();
      }
    }
  }

  /// Refreshes [user] from Firestore (e.g. right after sign-in).
  Future<void> refreshSession() async {
    final fb = FirebaseAuth.instance.currentUser;
    if (fb == null) {
      user.value = null;
      return;
    }
    final profile = await _repository.fetchUserProfile(fb.uid);
    if (profile == null) {
      await FirebaseAuth.instance.signOut();
      user.value = null;
      Get.snackbar('auth_login'.tr, 'auth_profile_missing'.tr);
      return;
    }
    user.value = profile;
  }

  Future<void> logout() async {
    await _repository.logout();
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  /// Routes user to the dashboard that matches [UserModel.role].
  void goToRoleHome(UserRole role) {
    switch (role) {
      case UserRole.student:
        Get.offAllNamed(AppRoutes.studentDashboard);
        break;
      case UserRole.teacher:
        Get.offAllNamed(AppRoutes.teacherDashboard);
        break;
      case UserRole.admin:
        Get.offAllNamed(AppRoutes.adminDashboard);
        break;
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }
}
