import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/controllers/paginated_list_controller.dart';
import '../../../core/extensions/context_ext.dart';
import '../states.dart';
import 'active_filter_chips.dart';
import 'list_controls.dart';
import 'pagination_bar.dart';

/// Complete list screen body for a [PaginatedListController]:
/// optional header, toolbar (search/filters/sort), active filter chips,
/// a responsive grid of items, pagination, pull-to-refresh, and the
/// loading / error / empty / no-results states.
///
/// Items are laid out in as many columns as fit [minItemWidth]; items in
/// the same row share a height.
class DataListView<T> extends StatefulWidget {
  const DataListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    this.header,
    this.searchHint,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyAction,
    this.minItemWidth = 340,
    this.maxColumns = 3,
  });

  final PaginatedListController<T> controller;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget? header;
  final String? searchHint;
  final IconData emptyIcon;
  final String? emptyTitle;
  final String? emptyMessage;
  final Widget? emptyAction;
  final double minItemWidth;
  final int maxColumns;

  @override
  State<DataListView<T>> createState() => _DataListViewState<T>();
}

class _DataListViewState<T> extends State<DataListView<T>> {
  final _scroll = ScrollController();
  late final Worker _pageWorker;

  PaginatedListController<T> get c => widget.controller;

  @override
  void initState() {
    super.initState();
    // New page → back to the top of the list.
    _pageWorker = ever<int>(c.page, (_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  @override
  void dispose() {
    _pageWorker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = AppSpacing.pagePadding(context.screenWidth);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                padding.left,
                padding.top,
                padding.right,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.header != null) ...[
                    widget.header!,
                    AppSpacing.gapMd,
                  ],
                  ListToolbar(controller: c, searchHint: widget.searchHint),
                  ActiveFilterChips(controller: c),
                ],
              ),
            ),
            // Thin progress line while reloading over existing items.
            Obx(
              () => SizedBox(
                height: 3,
                child: c.isLoading.value && c.items.isNotEmpty
                    ? const LinearProgressIndicator(minHeight: 3)
                    : null,
              ),
            ),
            Expanded(child: _body(context, padding)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding.left),
              child: PaginationBar(controller: c),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, EdgeInsets padding) {
    return Obx(() {
      final items = c.items;
      final error = c.error.value;

      if (items.isEmpty) {
        if (!c.hasLoaded.value || c.isLoading.value) {
          return LoadingView(message: 'loading'.tr);
        }
        if (error != null) {
          return ErrorView(message: error, onRetry: c.refreshList);
        }
        if (c.hasActiveQuery) {
          return EmptyView.noResults(
            action: OutlinedButton.icon(
              onPressed: c.clearFilters,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: Text('clear_filters'.tr),
            ),
          );
        }
        return EmptyView(
          icon: widget.emptyIcon,
          title: widget.emptyTitle,
          message: widget.emptyMessage,
          action: widget.emptyAction,
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Items are kept on screen when a reload fails.
          if (error != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                padding.left,
                AppSpacing.xs,
                padding.right,
                0,
              ),
              child: _InlineError(message: error, onRetry: c.refreshList),
            ),
          Expanded(child: _grid(context, items, padding)),
        ],
      );
    });
  }

  Widget _grid(BuildContext context, List<T> items, EdgeInsets padding) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final usable = constraints.maxWidth - padding.horizontal;
        final columns = math.max(
          1,
          math.min(
            widget.maxColumns,
            ((usable + AppSpacing.md) / (widget.minItemWidth + AppSpacing.md))
                .floor(),
          ),
        );
        final rows = (items.length / columns).ceil();

        return RefreshIndicator(
          onRefresh: c.refreshList,
          child: ListView.separated(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              padding.left,
              AppSpacing.sm,
              padding.right,
              AppSpacing.lg,
            ),
            itemCount: rows,
            separatorBuilder: (_, _) => AppSpacing.gapMd,
            itemBuilder: (context, row) {
              if (columns == 1) {
                return widget.itemBuilder(context, items[row]);
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < columns; col++) ...[
                      if (col > 0) AppSpacing.gapMd,
                      Expanded(
                        child: row * columns + col < items.length
                            ? widget.itemBuilder(
                                context,
                                items[row * columns + col],
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Material(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
            AppSpacing.gapSm,
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text('retry'.tr)),
          ],
        ),
      ),
    );
  }
}
