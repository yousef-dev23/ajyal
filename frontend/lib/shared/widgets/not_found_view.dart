import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import 'states.dart';

/// Shown for unknown routes (mistyped URL on the web).
class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: EmptyView(
          icon: Icons.explore_off_rounded,
          title: 'page_not_found'.tr,
          message: 'page_not_found_message'.tr,
          action: FilledButton.icon(
            onPressed: () => Get.offAllNamed(Routes.splash),
            icon: const Icon(Icons.home_rounded),
            label: Text('go_home'.tr),
          ),
        ),
      ),
    );
  }
}
