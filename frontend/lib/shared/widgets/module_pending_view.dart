import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_spacing.dart';
import '../../core/extensions/context_ext.dart';
import 'responsive_scaffold.dart';

/// Roadmap screen for a module whose route, permissions and navigation exist
/// but whose page is built in a later phase.
///
/// It says so plainly instead of pretending to be a finished screen, and is
/// replaced by the real view in the module's phase.
class ModulePendingView extends StatelessWidget {
  const ModulePendingView({
    super.key,
    required this.titleKey,
    required this.icon,
    required this.phaseKey,
  });

  final String titleKey;
  final IconData icon;

  /// `phase_week2` / `phase_week3` / `phase_week4`.
  final String phaseKey;

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: titleKey.tr,
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding(context.screenWidth),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: context.colors.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusXl,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 40,
                        color: context.colors.onPrimaryContainer,
                      ),
                    ),
                    AppSpacing.gapLg,
                    Text(
                      titleKey.tr,
                      textAlign: TextAlign.center,
                      style: context.texts.headlineSmall,
                    ),
                    AppSpacing.gapXs,
                    Text(
                      'module_pending_title'.tr,
                      textAlign: TextAlign.center,
                      style: context.texts.titleMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    AppSpacing.gapMd,
                    Text(
                      'module_pending_message'.trParams({'phase': phaseKey.tr}),
                      textAlign: TextAlign.center,
                      style: context.texts.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
