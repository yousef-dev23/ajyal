import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Confirmation dialog shown before destructive actions.
///
/// ```dart
/// if (await ConfirmDialog.show()) controller.delete(id);
/// ```
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    this.title,
    this.message,
    this.confirmLabel,
    this.destructive = true,
  });

  final String? title;
  final String? message;
  final String? confirmLabel;
  final bool destructive;

  /// Resolves to true only when the user confirms.
  static Future<bool> show({
    String? title,
    String? message,
    String? confirmLabel,
    bool destructive = true,
  }) async {
    final result = await Get.dialog<bool>(
      ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      icon: Icon(
        destructive ? Icons.delete_outline_rounded : Icons.help_outline_rounded,
        color: destructive ? scheme.error : scheme.primary,
      ),
      title: Text(title ?? 'confirm_delete_title'.tr),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Text(message ?? 'confirm_delete_message'.tr),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                )
              : null,
          onPressed: () => Get.back(result: true),
          child: Text(confirmLabel ?? (destructive ? 'delete' : 'confirm').tr),
        ),
      ],
    );
  }
}
