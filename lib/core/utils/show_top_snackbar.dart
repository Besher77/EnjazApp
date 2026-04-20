import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Snackbar أعلى الشاشة حتى لا يغطي أزرار أسفل الصفحة.
void showTopSnackbar(String title, String message) {
  Get.closeAllSnackbars();
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    duration: const Duration(seconds: 4),
    borderRadius: 12,
    maxWidth: 480,
  );
}
