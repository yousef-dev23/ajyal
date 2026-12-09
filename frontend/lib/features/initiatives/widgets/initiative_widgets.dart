import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions/plural_ext.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../core/extensions/date_ext.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/initiative.dart';

/// "8 Dec 2026 – 28 Feb 2027", or "Starts 8 Dec 2026" without an end date.
String initiativeSchedule(Initiative i) {
  final end = i.endDate;
  if (end == null) {
    return 'starts_on'.trParams({'date': i.startDate.toShort()});
  }
  return 'date_range'.trParams({
    'start': i.startDate.toShort(),
    'end': end.toShort(),
  });
}

/// Small pill with the category icon and name.
class CategoryTag extends StatelessWidget {
  const CategoryTag({super.key, required this.category});

  final InitiativeCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 14, color: scheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              category.labelKey.tr,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon + text line used for location, dates, organization...
class MetaLine extends StatelessWidget {
  const MetaLine({
    super.key,
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// List card: status and category, title, short description, where/when/
/// who, and participation figures when the data includes them.
class InitiativeCard extends StatelessWidget {
  const InitiativeCard({super.key, required this.initiative, this.onTap});

  final Initiative initiative;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final i = initiative;
    final muted = context.texts.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  StatusChip.fromApi(i.status.apiValue),
                  CategoryTag(category: i.category),
                ],
              ),
              AppSpacing.gapSm,
              Text(
                i.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.texts.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                i.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
              AppSpacing.gapSm,
              MetaLine(icon: Icons.place_outlined, text: i.locationName),
              MetaLine(icon: Icons.event_outlined, text: initiativeSchedule(i)),
              if (i.organization != null)
                MetaLine(
                  icon: Icons.apartment_outlined,
                  text: i.organization!.name,
                ),
              const Divider(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xxs,
                children: [
                  _Figure(
                    icon: Icons.people_alt_outlined,
                    text: 'beneficiaries_count'.trCount(i.targetBeneficiaries),
                  ),
                  if (i.assignmentsCount != null)
                    _Figure(
                      icon: Icons.volunteer_activism_outlined,
                      text: 'volunteers_count'.trCount(i.assignmentsCount!),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: context.colors.primary),
        const SizedBox(width: AppSpacing.xxs),
        Text(text, style: context.texts.labelMedium),
      ],
    );
  }
}
