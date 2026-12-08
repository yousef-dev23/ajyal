import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// `Get.success('saved_successfully'.tr)` / `Get.failure(message)`.
///
/// Custom Dart extension on GetX (framework requirement).
extension GetSnackX on GetInterface {
  void success(String message) => _show(
    title: 'success'.tr,
    message: message,
    background: const Color(0xFF1B7F4B),
    icon: Icons.check_circle_rounded,
  );

  void failure(String message) => _show(
    title: 'error'.tr,
    message: message,
    background: const Color(0xFFB3261E),
    icon: Icons.error_rounded,
  );

  void info(String message) => _show(
    title: 'info'.tr,
    message: message,
    background: const Color(0xFF2B4C7E),
    icon: Icons.info_rounded,
  );

  void _show({
    required String title,
    required String message,
    required Color background,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      backgroundColor: background,
      colorText: Colors.white,
      icon: Icon(icon, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      maxWidth: 560,
      duration: const Duration(seconds: 4),
      isDismissible: true,
    );
  }
}
