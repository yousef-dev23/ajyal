import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_layout.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return AuthLayout(
      title: 'welcome_back'.tr,
      subtitle: 'login_subtitle'.tr,
      child: Form(
        key: c.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: c.emailCtrl,
              label: 'email'.tr,
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.email],
              validator: Validators.compose([
                Validators.required,
                Validators.email,
              ]),
            ),
            AppSpacing.gapMd,
            AppTextField(
              controller: c.passwordCtrl,
              label: 'password'.tr,
              icon: Icons.lock_outline_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: Validators.required,
              onSubmitted: (_) => c.submit(),
            ),
            AppSpacing.gapLg,
            Obx(
              () => AppButton(
                label: 'sign_in'.tr,
                icon: Icons.login_rounded,
                isLoading: c.isSubmitting.value,
                onPressed: c.submit,
                expand: true,
              ),
            ),
            AppSpacing.gapLg,
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('no_account'.tr),
                TextButton(
                  onPressed: () => Get.offNamed(Routes.register),
                  child: Text('create_account'.tr),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
