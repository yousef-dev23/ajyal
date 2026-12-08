import 'package:flutter/material.dart';

enum AppButtonVariant { filled, tonal, outlined, text, danger }

/// Button that shows a spinner and ignores taps while [isLoading].
///
/// Wrap in `Obx` when [isLoading] comes from a controller:
/// `Obx(() => AppButton(label: 'save'.tr, isLoading: c.saving.value, onPressed: c.save))`
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = AppButtonVariant.filled,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final AppButtonVariant variant;

  /// Stretch to the available width (forms on phones).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !isLoading;
    final callback = enabled ? onPressed : null;

    final spinnerColor = switch (variant) {
      AppButtonVariant.filled => scheme.onPrimary,
      AppButtonVariant.danger => scheme.onError,
      AppButtonVariant.tonal => scheme.onSecondaryContainer,
      _ => scheme.primary,
    };

    final Widget? leading = isLoading
        ? SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: spinnerColor,
            ),
          )
        : (icon != null ? Icon(icon, size: 20) : null);

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: 8)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    final button = switch (variant) {
      AppButtonVariant.filled => FilledButton(
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: callback, child: child),
      AppButtonVariant.danger => FilledButton(
        onPressed: callback,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.error,
          foregroundColor: scheme.onError,
        ),
        child: child,
      ),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: isLoading ? label : null,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
