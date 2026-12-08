import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../controllers/settings_controller.dart';
import '../models/user_preferences.dart';

/// Theme, language and notification preferences.
///
/// [SettingsController] is permanent (registered in the initial binding),
/// so this page needs no binding of its own.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ResponsiveScaffold(
      title: 'settings'.tr,
      body: Align(
        alignment: AlignmentDirectional.topCenter,
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding(context.screenWidth),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(
                  () => c.isLoading.value
                      ? const LinearProgressIndicator()
                      : const SizedBox(height: 4),
                ),
                AppSpacing.gapSm,
                _Section(
                  title: 'appearance'.tr,
                  icon: Icons.palette_outlined,
                  children: [
                    _Labeled(
                      label: 'theme'.tr,
                      child: Obx(
                        () => SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: const Icon(Icons.light_mode_outlined),
                              label: Text('theme_light'.tr),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: const Icon(Icons.dark_mode_outlined),
                              label: Text('theme_dark'.tr),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: const Icon(Icons.brightness_auto_outlined),
                              label: Text('theme_system'.tr),
                            ),
                          ],
                          selected: {c.themeMode.value},
                          onSelectionChanged: (s) => c.setThemeMode(s.first),
                        ),
                      ),
                    ),
                    AppSpacing.gapLg,
                    _Labeled(
                      label: 'language'.tr,
                      child: Obx(
                        () => SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: 'ar',
                              label: Text('language_ar'.tr),
                            ),
                            ButtonSegment(
                              value: 'en',
                              label: Text('language_en'.tr),
                            ),
                          ],
                          selected: {c.languageCode.value},
                          onSelectionChanged: (s) => c.setLanguage(s.first),
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,
                _Section(
                  title: 'notification_prefs'.tr,
                  icon: Icons.notifications_active_outlined,
                  children: [
                    Obx(() {
                      final n = c.notifications.value;
                      final busy = c.isSaving.value;
                      void set(NotificationPrefs next) =>
                          c.setNotifications(next);
                      return Column(
                        children: [
                          _PrefSwitch(
                            title: 'notif_email'.tr,
                            subtitle: 'notif_email_desc'.tr,
                            value: n.email,
                            enabled: !busy,
                            onChanged: (v) => set(n.copyWith(email: v)),
                          ),
                          _PrefSwitch(
                            title: 'notif_in_app'.tr,
                            subtitle: 'notif_in_app_desc'.tr,
                            value: n.inApp,
                            enabled: !busy,
                            onChanged: (v) => set(n.copyWith(inApp: v)),
                          ),
                          _PrefSwitch(
                            title: 'notif_assignment_alerts'.tr,
                            subtitle: 'notif_assignment_alerts_desc'.tr,
                            value: n.assignmentAlerts,
                            enabled: !busy,
                            onChanged: (v) =>
                                set(n.copyWith(assignmentAlerts: v)),
                          ),
                          _PrefSwitch(
                            title: 'notif_weekly_summary'.tr,
                            subtitle: 'notif_weekly_summary_desc'.tr,
                            value: n.weeklySummary,
                            enabled: !busy,
                            onChanged: (v) => set(n.copyWith(weeklySummary: v)),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                AppSpacing.gapLg,
                Row(
                  children: [
                    Icon(
                      Icons.cloud_done_outlined,
                      size: 18,
                      color: context.colors.onSurfaceVariant,
                    ),
                    AppSpacing.gapXs,
                    Expanded(
                      child: Text(
                        'settings_sync_hint'.tr,
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Obx(
                    () => AppButton(
                      label: 'reset_preferences'.tr,
                      icon: Icons.restart_alt_rounded,
                      variant: AppButtonVariant.outlined,
                      isLoading: c.isSaving.value,
                      onPressed: () async {
                        final ok = await ConfirmDialog.show(
                          title: 'reset_preferences'.tr,
                          message: 'reset_preferences_confirm'.tr,
                          confirmLabel: 'confirm'.tr,
                          destructive: false,
                        );
                        if (ok) await c.resetToDefaults();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: context.colors.primary),
                AppSpacing.gapSm,
                Expanded(child: Text(title, style: context.texts.titleMedium)),
              ],
            ),
            AppSpacing.gapLg,
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.texts.labelLarge),
        AppSpacing.gapXs,
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: child),
      ],
    );
  }
}

class _PrefSwitch extends StatelessWidget {
  const _PrefSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: enabled ? onChanged : null,
    );
  }
}
