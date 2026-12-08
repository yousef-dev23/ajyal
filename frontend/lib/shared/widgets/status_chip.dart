import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

enum StatusTone { success, warning, danger, info, neutral }

/// Small colored label for statuses. Color is never the only signal:
/// the text always names the status.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  /// Builds a chip from a backend status value (InitiativeStatus,
  /// AssignmentStatus, ProposalStatus). Label key: `status_<value>`.
  factory StatusChip.fromApi(String status, {Key? key}) {
    final value = status.toUpperCase();
    return StatusChip(
      key: key,
      label: 'status_${value.toLowerCase()}'.tr,
      tone: toneFor(value),
    );
  }

  final String label;
  final StatusTone tone;

  static StatusTone toneFor(String apiStatus) => switch (apiStatus) {
    'ACTIVE' || 'CONFIRMED' || 'APPROVED' || 'ELIGIBLE' => StatusTone.success,
    'SUBMITTED' || 'NEEDS_REVIEW' => StatusTone.warning,
    'CANCELLED' || 'REJECTED' || 'NOT_ELIGIBLE' => StatusTone.danger,
    'ASSIGNED' || 'COMPLETED' => StatusTone.info,
    _ => StatusTone.neutral,
  };

  static Color colorFor(StatusTone tone) => switch (tone) {
    StatusTone.success => AppColors.success,
    StatusTone.warning => AppColors.warning,
    StatusTone.danger => AppColors.danger,
    StatusTone.info => AppColors.info,
    StatusTone.neutral => AppColors.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = colorFor(tone);
    final fg = isDark ? AppColors.onDark(base) : base;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: base.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
