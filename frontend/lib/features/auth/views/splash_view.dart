import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/states.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isOffline.value) {
            return ErrorView(
              title: 'offline_title'.tr,
              message: 'offline_message'.tr,
              onRetry: controller.restore,
              actions: [
                OutlinedButton(
                  onPressed: controller.signInAgain,
                  child: Text('sign_in_again'.tr),
                ),
              ],
            );
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 64),
                AppSpacing.gapXl,
                LoadingView(message: 'restoring_session'.tr),
              ],
            ),
          );
        }),
      ),
    );
  }
}
