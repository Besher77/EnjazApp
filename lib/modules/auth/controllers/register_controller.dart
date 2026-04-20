import 'package:enjaz_app/core/utils/show_top_snackbar.dart';
import 'package:enjaz_app/core/utils/validators.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:enjaz_app/modules/classes/data/class_repository.dart';
import 'package:enjaz_app/modules/classes/model/class_room_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Registration screen logic (MVC **Controller**).
class RegisterController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final nationalIdCtrl = TextEditingController();
  final dobDisplayCtrl = TextEditingController();

  final AuthRepository _repository = Get.find<AuthRepository>();
  final ClassRepository _classes = Get.find<ClassRepository>();

  final Rx<UserRole?> selectedRole = Rx<UserRole?>(null);
  final Rxn<DateTime> dob = Rxn<DateTime>();
  final RxBool loading = false.obs;
  final RxList<ClassRoomModel> classes = <ClassRoomModel>[].obs;
  final RxBool classesLoading = false.obs;
  final Rxn<String> selectedClassId = Rxn<String>();

  String? validateName(String? v) =>
      AppValidators.required(v, 'validation_required');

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

  String? validateDob(DateTime? v) =>
      v == null ? 'validation_required' : null;

  String? validateRole(UserRole? v) =>
      v == null ? 'validation_required' : null;

  String? validateTeacherClass() {
    if (selectedRole.value != UserRole.teacher) return null;
    final id = selectedClassId.value;
    if (id == null || id.isEmpty) return 'validation_class_required_teacher';
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    loadClasses();
  }

  Future<void> loadClasses() async {
    classesLoading.value = true;
    try {
      final list = await _classes.fetchAll();
      classes.assignAll(list);
      if (selectedClassId.value != null &&
          !list.any((c) => c.id == selectedClassId.value)) {
        selectedClassId.value = null;
      }
    } finally {
      classesLoading.value = false;
    }
  }

  Future<void> pickDob(BuildContext context) async {
    final now = DateTime.now();
    final initial = dob.value ?? DateTime(now.year - 18);
    final first = DateTime(1900);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? DateTime(now.year - 18) : initial,
      firstDate: first,
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );
    if (picked != null) {
      dob.value = picked;
      dobDisplayCtrl.text = dobLabel;
      formKey.currentState?.validate();
    }
  }

  String get dobLabel {
    final d = dob.value;
    if (d == null) return '';
    final loc = Get.locale?.toString() ?? 'en_US';
    return DateFormat.yMMMd(loc).format(d);
  }

  Future<void> submit() async {
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;
    final roleErr = validateRole(selectedRole.value);
    if (roleErr != null) {
      Get.snackbar('auth_register'.tr, roleErr.tr);
      return;
    }
    final dobErr = validateDob(dob.value);
    if (dobErr != null) {
      Get.snackbar('auth_register'.tr, dobErr.tr);
      return;
    }
    final classErr = validateTeacherClass();
    if (classErr != null) {
      Get.snackbar('auth_register'.tr, classErr.tr);
      return;
    }
    loading.value = true;
    try {
      final d = dob.value!;
      final iso =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final role = selectedRole.value!;
      final classId = switch (role) {
        UserRole.teacher => selectedClassId.value,
        UserRole.student =>
          (selectedClassId.value != null && selectedClassId.value!.isNotEmpty)
              ? selectedClassId.value
              : null,
        _ => null,
      };
      final err = await _repository.register(
        fullName: nameCtrl.text,
        email: emailCtrl.text,
        password: passwordCtrl.text,
        role: role,
        dateOfBirthIso: iso,
        nationalId: nationalIdCtrl.text,
        classId: classId,
      );
      if (err != null) {
        Get.snackbar('auth_register'.tr, err.tr);
        return;
      }
      final auth = Get.find<AuthController>();
      await auth.refreshSession();
      final u = auth.user.value;
      if (u == null) {
        Get.snackbar('auth_register'.tr, 'auth_register_failed'.tr);
        return;
      }
      showTopSnackbar('auth_verify_title'.tr, 'auth_verify_email_sent'.tr);
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    nationalIdCtrl.dispose();
    dobDisplayCtrl.dispose();
    super.onClose();
  }
}
