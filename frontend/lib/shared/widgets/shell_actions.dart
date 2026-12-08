import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/extensions/context_ext.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/settings/controllers/settings_controller.dart';
import 'user_avatar.dart';

/// Switches Arabic ↔ English. Shows the *other* language's name so the
/// control stays recognizable to someone who cannot read the current one.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    if (compact) {
      return IconButton(
        tooltip: 'switch_language_tooltip'.tr,
        icon: const Icon(Icons.translate_rounded),
        onPressed: settings.toggleLanguage,
      );
    }
    return Tooltip(
      message: 'switch_language_tooltip'.tr,
      child: TextButton.icon(
        onPressed: settings.toggleLanguage,
        icon: const Icon(Icons.translate_rounded, size: 20),
        label: Text('switch_language'.tr),
      ),
    );
  }
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: 'toggle_theme'.tr,
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: settings.toggleTheme,
    );
  }
}

class NotificationsButton extends StatelessWidget {
  const NotificationsButton({super.key});

  @override
  Widget build(BuildContext context) {
    // The unread badge is wired to GET /notifications/unread-count when the
    // notifications module is built.
    return IconButton(
      tooltip: 'notifications'.tr,
      icon: const Icon(Icons.notifications_none_rounded),
      onPressed: () {
        if (Get.currentRoute != Routes.notifications) {
          Get.toNamed(Routes.notifications);
        }
      },
    );
  }
}

enum _AccountAction { profile, settings, language, signOut }

/// Avatar button with profile, settings, language and sign-out.
class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final settings = Get.find<SettingsController>();
    return Obx(() {
      final user = auth.user.value;
      if (user == null) return const SizedBox.shrink();
      return PopupMenuButton<_AccountAction>(
        tooltip: 'account_menu'.tr,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 8),
        onSelected: (action) {
          switch (action) {
            case _AccountAction.profile:
              Get.toNamed(Routes.profile);
            case _AccountAction.settings:
              Get.toNamed(Routes.settings);
            case _AccountAction.language:
              settings.toggleLanguage();
            case _AccountAction.signOut:
              auth.logout();
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: context.texts.titleSmall?.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
                Text(
                  '${user.role.labelKey.tr} · ${user.email}',
                  style: context.texts.bodySmall,
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _AccountAction.profile,
            child: ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text('profile'.tr),
            ),
          ),
          PopupMenuItem(
            value: _AccountAction.settings,
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text('settings'.tr),
            ),
          ),
          PopupMenuItem(
            value: _AccountAction.language,
            child: ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: Text('switch_language'.tr),
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _AccountAction.signOut,
            child: ListTile(
              leading: Icon(Icons.logout_rounded, color: context.colors.error),
              title: Text(
                'sign_out'.tr,
                style: TextStyle(color: context.colors.error),
              ),
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: UserAvatar(name: user.name, imageUrl: user.avatarUrl),
        ),
      );
    });
  }
}
