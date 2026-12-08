import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../controllers/register_controller.dart';
import '../widgets/auth_layout.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return AuthLayout(
      title: 'register_title'.tr,
      subtitle: 'register_subtitle'.tr,
      child: Form(
        key: c.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: c.nameCtrl,
              label: 'full_name'.tr,
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: Validators.compose([
                Validators.required,
                Validators.minLength(3),
              ]),
            ),
            AppSpacing.gapMd,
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
              controller: c.phoneCtrl,
              label: 'phone'.tr,
              hint: 'phone_hint'.tr,
              icon: Icons.phone_iphone_rounded,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: Validators.compose([
                Validators.required,
                Validators.phone,
              ]),
            ),
            AppSpacing.gapMd,
            AppTextField(
              controller: c.passwordCtrl,
              label: 'password'.tr,
              icon: Icons.lock_outline_rounded,
              isPassword: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: Validators.compose([
                Validators.required,
                Validators.password,
              ]),
            ),
            AppSpacing.gapMd,
            AppTextField(
              controller: c.confirmCtrl,
              label: 'confirm_password'.tr,
              icon: Icons.lock_reset_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: Validators.compose([
                Validators.required,
                Validators.matches(() => c.passwordCtrl.text),
              ]),
              onSubmitted: (_) => c.submit(),
            ),
            AppSpacing.gapLg,
            Obx(
              () => AppButton(
                label: 'create_account'.tr,
                icon: Icons.person_add_alt_1_rounded,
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
                Text('have_account'.tr),
                TextButton(
                  onPressed: () => Get.offNamed(Routes.login),
                  child: Text('sign_in'.tr),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
