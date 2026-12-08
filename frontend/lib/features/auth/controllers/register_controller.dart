import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/extensions/get_snack_ext.dart';
import '../models/auth_session.dart';
import 'auth_controller.dart';

class RegisterController extends GetxController {
  RegisterController(this._auth);
  final AuthController _auth;

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  final isSubmitting = false.obs;

  Future<void> submit() async {
    if (isSubmitting.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting.value = true;
    try {
      final signedIn = await _auth.register(
        RegisterRequest(
          name: nameCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          password: passwordCtrl.text,
          phone: phoneCtrl.text.replaceAll(RegExp(r'[\s-]'), ''),
        ),
      );
      if (!signedIn) {
        Get.offAllNamed(Routes.login);
        Get.success('registered_sign_in'.tr);
      }
    } on ApiException catch (e) {
      Get.failure(e.message);
    } finally {
      if (!isClosed) isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.onClose();
  }
}
