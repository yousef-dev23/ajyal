import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions/plural_ext.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../shared/widgets/list/data_list_view.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../controllers/initiatives_list_controller.dart';
import '../models/initiative.dart';
import '../widgets/initiative_widgets.dart';

class InitiativesListView extends GetView<InitiativesListController> {
  const InitiativesListView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final isMobile = context.isMobile;
    return ResponsiveScaffold(
      title: 'initiatives'.tr,
      actions: [
        IconButton(
          tooltip: 'refresh'.tr,
          icon: const Icon(Icons.refresh_rounded),
          onPressed: c.refreshList,
        ),
      ],
      floatingActionButton: isMobile
          ? Obx(
              () => c.canCreate
                  ? FloatingActionButton.extended(
                      onPressed: c.openCreate,
                      icon: const Icon(Icons.add_rounded),
                      label: Text('new_initiative'.tr),
                    )
                  : const SizedBox.shrink(),
            )
          : null,
      body: DataListView<Initiative>(
        controller: c,
        searchHint: 'initiatives_search_hint'.tr,
        header: _Header(controller: c, showCreate: !isMobile),
        itemBuilder: (context, initiative) => InitiativeCard(
          initiative: initiative,
          onTap: () => c.openDetails(initiative),
        ),
        emptyIcon: Icons.volunteer_activism_outlined,
        emptyTitle: 'initiatives_empty_title'.tr,
        emptyMessage: c.canCreate
            ? 'initiatives_empty_staff'.tr
            : 'initiatives_empty_volunteer'.tr,
        emptyAction: c.canCreate
            ? FilledButton.icon(
                onPressed: c.openCreate,
                icon: const Icon(Icons.add_rounded),
                label: Text('new_initiative'.tr),
              )
            : null,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller, required this.showCreate});

  final InitiativesListController controller;
  final bool showCreate;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'initiatives_intro'.tr,
                style: context.texts.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Obx(() {
                if (!controller.hasLoaded.value) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(
                    'initiatives_total'.trCount(controller.total.value),
                    style: context.texts.labelMedium,
                  ),
                );
              }),
            ],
          ),
        ),
        if (showCreate)
          Obx(
            () => controller.canCreate
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.md,
                    ),
                    child: FilledButton.icon(
                      onPressed: controller.openCreate,
                      icon: const Icon(Icons.add_rounded),
                      label: Text('new_initiative'.tr),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
