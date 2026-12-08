import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_spacing.dart';

/// App logo: a rounded tile with the Arabic initial, plus the name.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 40,
    this.showName = true,
    this.onDark = false,
  });

  final double size;
  final bool showName;

  /// Use light text when placed on the brand-colored panel.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tileColor = onDark ? Colors.white : scheme.primary;
    final glyphColor = onDark ? scheme.primary : scheme.onPrimary;
    final textColor = onDark ? Colors.white : scheme.onSurface;

    return Semantics(
      label: 'app_name'.tr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(size * 0.3),
            ),
            child: ExcludeSemantics(
              child: Text(
                'أ',
                style: TextStyle(
                  color: glyphColor,
                  fontSize: size * 0.55,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ),
          if (showName) ...[
            const SizedBox(width: AppSpacing.sm),
            ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'app_name'.tr,
                    style: TextStyle(
                      color: textColor,
                      fontSize: size * 0.45,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'app_name_native'.tr,
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                      fontSize: size * 0.28,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
