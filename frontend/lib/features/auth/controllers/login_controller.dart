import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/extensions/get_snack_ext.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  LoginController(this._auth);
  final AuthController _auth;

  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isSubmitting = false.obs;

  Future<void> submit() async {
    if (isSubmitting.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting.value = true;
    try {
      await _auth.login(email: emailCtrl.text, password: passwordCtrl.text);
    } on ApiException catch (e) {
      Get.failure(e.message);
    } finally {
      // The page may already be disposed after a successful navigation.
      if (!isClosed) isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
