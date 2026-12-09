import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/controllers/paginated_list_controller.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../core/extensions/number_ext.dart';

/// Page navigation for a [PaginatedListController].
///
/// Shows the visible range and total, previous/next (disabled at the ends
/// and while loading), and a page-size selector on wide layouts. Chevrons
/// mirror automatically in right-to-left layouts.
class PaginationBar extends StatelessWidget {
  const PaginationBar({super.key, required this.controller});

  final PaginatedListController<dynamic> controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        return Obx(() {
          final c = controller;
          final total = c.total.value;
          if (total == 0 || c.items.isEmpty) return const SizedBox.shrink();

          final page = c.page.value;
          final pages = c.totalPages.value;
          final from = (page - 1) * c.pageSize.value + 1;
          final to = from + c.items.length - 1;
          final busy = c.isLoading.value;
          final muted = context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          );

          final pageLabel = Text(
            'page_of'.trParams({
              'page': page.formatCount(),
              'total': pages.formatCount(),
            }),
            style: context.texts.labelLarge,
          );

          final nav = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'previous_page'.tr,
                onPressed: c.hasPrevious && !busy ? c.previousPage : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Semantics(liveRegion: true, child: pageLabel),
              IconButton(
                tooltip: 'next_page'.tr,
                onPressed: c.hasNext && !busy ? c.nextPage : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          );

          final range = Text(
            'showing_range'.trParams({
              'first': from.formatCount(),
              'last': to.formatCount(),
              'total': total.formatCount(),
            }),
            style: muted,
          );

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: compact
                ? Column(mainAxisSize: MainAxisSize.min, children: [range, nav])
                : Row(
                    children: [
                      Expanded(child: range),
                      Text('per_page'.tr, style: muted),
                      AppSpacing.gapXs,
                      DropdownButton<int>(
                        value: c.pageSize.value,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        items: [
                          for (final s
                              in PaginatedListController.pageSizeOptions)
                            DropdownMenuItem(
                              value: s,
                              child: Text(s.formatCount()),
                            ),
                        ],
                        onChanged: busy
                            ? null
                            : (s) => s == null ? null : c.setPageSize(s),
                      ),
                      AppSpacing.gapMd,
                      nav,
                    ],
                  ),
          );
        });
      },
    );
  }
}
