import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/shell_actions.dart';

/// Layout for sign-in and registration.
///
/// Desktop: brand panel on the start side, form on the end side.
/// Phone/tablet: a single centered column.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final form = _FormSide(title: title, subtitle: subtitle, child: child);

    return Scaffold(
      body: SafeArea(
        child: isDesktop
            ? Row(
                children: [
                  const Expanded(flex: 5, child: _BrandPanel()),
                  Expanded(flex: 6, child: form),
                ],
              )
            : form,
      ),
    );
  }
}

class _FormSide extends StatelessWidget {
  const _FormSide({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [LanguageToggleButton(), ThemeToggleButton()],
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!context.isDesktop) ...[
                        const Center(child: BrandMark(size: 52)),
                        AppSpacing.gapXl,
                      ],
                      Text(title, style: context.texts.headlineMedium),
                      AppSpacing.gapXs,
                      Text(
                        subtitle,
                        style: context.texts.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      AppSpacing.gapLg,
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final top = isDark ? const Color(0xFF0A4F4A) : const Color(0xFF0E6E66);
    final bottom = isDark ? const Color(0xFF062E2B) : const Color(0xFF0A4F4A);

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [top, bottom],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandMark(size: 48, onDark: true),
          const Spacer(),
          Text(
            'app_tagline'.tr,
            style: context.texts.headlineMedium?.copyWith(
              color: Colors.white,
              height: 1.3,
            ),
          ),
          AppSpacing.gapMd,
          Text(
            'app_tagline_long'.tr,
            style: context.texts.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          AppSpacing.gapXl,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final key in ['initiatives', 'volunteers', 'proposals'])
                Chip(
                  label: Text(key.tr),
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  labelStyle: const TextStyle(color: Colors.white),
                ),
            ],
          ),
          const Spacer(flex: 2),
          Text(
            '© ${DateTime.now().year} ${'app_name'.tr}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
