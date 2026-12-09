import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/controllers/list_query.dart';
import '../../../core/controllers/paginated_list_controller.dart';
import '../../../core/extensions/context_ext.dart';
import '../app_dropdown.dart';
import 'list_search_field.dart';

/// Search, filters and sort for a [PaginatedListController].
///
/// Wide: everything inline. Narrow: search on its own row, then a
/// "Filters" button (opens a sheet) and the sort control.
class ListToolbar extends StatelessWidget {
  const ListToolbar({super.key, required this.controller, this.searchHint});

  final PaginatedListController<dynamic> controller;
  final String? searchHint;

  /// Below this available width the filters move into a sheet.
  static const compactWidth = 760.0;

  @override
  Widget build(BuildContext context) {
    final search = ListSearchField(controller: controller, hint: searchHint);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < compactWidth;
        return Obx(() {
          // Filter specs may be static; reading the filters keeps this Obx
          // subscribed to at least one observable.
          controller.filters.length;
          final specs = controller.filterSpecs;
          final hasSort = controller.sortSpecs.length > 1;
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                search,
                if (specs.isNotEmpty || hasSort) ...[
                  AppSpacing.gapSm,
                  Row(
                    children: [
                      if (specs.isNotEmpty)
                        _FiltersButton(controller: controller),
                      // The sort label shrinks (ellipsis) on narrow phones.
                      if (hasSort)
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: ListSortControl(controller: controller),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 3, child: search),
              for (final spec in specs) ...[
                AppSpacing.gapSm,
                Expanded(
                  flex: 2,
                  child: FilterDropdown(controller: controller, spec: spec),
                ),
              ],
              if (hasSort) ...[
                AppSpacing.gapSm,
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: ListSortControl(controller: controller),
                ),
              ],
            ],
          );
        });
      },
    );
  }
}

/// Dropdown for one [FilterSpec]; the first entry means "all".
class FilterDropdown extends StatelessWidget {
  const FilterDropdown({
    super.key,
    required this.controller,
    required this.spec,
  });

  final PaginatedListController<dynamic> controller;
  final FilterSpec spec;

  static const _all = '';

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AppDropdown<String>(
        label: spec.label,
        icon: spec.icon,
        value: controller.filters[spec.key] ?? _all,
        options: [
          DropdownOption(_all, 'filter_all'.tr),
          for (final o in spec.options) DropdownOption(o.value, o.label),
        ],
        onChanged: (v) => controller.setFilter(spec.key, v),
      ),
    );
  }
}

class _FiltersButton extends StatelessWidget {
  const _FiltersButton({required this.controller});

  final PaginatedListController<dynamic> controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.activeFilterCount;
      return OutlinedButton.icon(
        onPressed: () => showFilterSheet(context, controller),
        icon: Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: const Icon(Icons.tune_rounded),
        ),
        label: Text('filters'.tr),
      );
    });
  }
}

/// Filters in a bottom sheet (phones). Changes apply immediately.
Future<void> showFilterSheet(
  BuildContext context,
  PaginatedListController<dynamic> controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('filters'.tr, style: context.texts.titleLarge),
            AppSpacing.gapLg,
            for (final spec in controller.filterSpecs) ...[
              FilterDropdown(controller: controller, spec: spec),
              AppSpacing.gapMd,
            ],
            AppSpacing.gapXs,
            // Stacks the buttons when a long translation leaves no room.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: AppSpacing.xs,
              children: [
                TextButton(
                  onPressed: controller.activeFilterCount == 0
                      ? null
                      : () {
                          for (final spec in controller.filterSpecs) {
                            controller.removeFilter(spec.key);
                          }
                        },
                  child: Text('reset_filters'.tr),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('done'.tr),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Sort field menu plus an ascending/descending toggle.
class ListSortControl extends StatelessWidget {
  const ListSortControl({super.key, required this.controller});

  final PaginatedListController<dynamic> controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final specs = controller.sortSpecs;
      final current = specs.firstWhereOrNull(
        (s) => s.field == controller.sortBy.value,
      );
      final ascending = controller.order.value == SortOrder.asc;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: MenuAnchor(
              menuChildren: [
                for (final s in specs)
                  MenuItemButton(
                    leadingIcon: Icon(
                      s.field == controller.sortBy.value
                          ? Icons.check_rounded
                          : null,
                    ),
                    onPressed: () => controller.setSort(s.field),
                    child: Text(s.label),
                  ),
              ],
              builder: (context, menu, _) => TextButton.icon(
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                icon: const Icon(Icons.sort_rounded),
                label: Text(
                  'sort_by_value'.trParams({'value': current?.label ?? ''}),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: (ascending ? 'sort_ascending' : 'sort_descending').tr,
            onPressed: controller.toggleOrder,
            icon: Icon(
              ascending
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
            ),
          ),
        ],
      );
    });
  }
}
