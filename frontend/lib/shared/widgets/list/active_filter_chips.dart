import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/controllers/paginated_list_controller.dart';

/// Removable chips for the active search and filters, plus "Clear all".
/// Renders nothing when no search or filter is active.
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({super.key, required this.controller});

  final PaginatedListController<dynamic> controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.hasActiveQuery) return const SizedBox.shrink();
      final search = controller.search.value.trim();
      final specs = {for (final s in controller.filterSpecs) s.key: s};

      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (search.isNotEmpty)
              InputChip(
                avatar: const Icon(Icons.search_rounded, size: 18),
                label: Text('“$search”'),
                deleteButtonTooltipMessage: 'remove_filter'.tr,
                onDeleted: () {
                  controller.setSearch('');
                  controller.searchNow();
                },
              ),
            for (final entry in controller.filters.entries)
              InputChip(
                label: Text(
                  '${specs[entry.key]?.label ?? entry.key}: '
                  '${specs[entry.key]?.labelFor(entry.value) ?? entry.value}',
                ),
                deleteButtonTooltipMessage: 'remove_filter'.tr,
                onDeleted: () => controller.removeFilter(entry.key),
              ),
            TextButton.icon(
              onPressed: controller.clearFilters,
              icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
              label: Text('clear_filters'.tr),
            ),
          ],
        ),
      );
    });
  }
}
