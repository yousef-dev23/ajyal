import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions/plural_ext.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../core/extensions/date_ext.dart';
import '../../../core/extensions/number_ext.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/status_chip.dart';
import '../controllers/initiative_details_controller.dart';
import '../models/initiative.dart';
import '../widgets/initiative_widgets.dart';

class InitiativeDetailsView extends GetView<InitiativeDetailsController> {
  const InitiativeDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ResponsiveScaffold(
      title: 'initiative_details'.tr,
      actions: [
        IconButton(
          tooltip: 'refresh'.tr,
          icon: const Icon(Icons.refresh_rounded),
          onPressed: c.load,
        ),
      ],
      body: Obx(() {
        final initiative = c.initiative.value;
        if (c.notFound.value) {
          return EmptyView(
            icon: Icons.search_off_rounded,
            title: 'initiative_not_found_title'.tr,
            message: 'initiative_not_found_message'.tr,
            action: OutlinedButton.icon(
              onPressed: c.backToList,
              icon: const BackButtonIcon(),
              label: Text('back_to_initiatives'.tr),
            ),
          );
        }
        if (initiative == null) {
          if (c.error.value != null) {
            return ErrorView(message: c.error.value!, onRetry: c.load);
          }
          return LoadingView(message: 'loading'.tr);
        }
        return Stack(
          children: [
            _DetailsBody(controller: c, initiative: initiative),
            if (c.isLoading.value)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 3),
              ),
          ],
        );
      }),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({required this.controller, required this.initiative});

  final InitiativeDetailsController controller;
  final Initiative initiative;

  @override
  Widget build(BuildContext context) {
    final i = initiative;
    final padding = AppSpacing.pagePadding(context.screenWidth);

    final about = _Section(
      title: 'about_initiative'.tr,
      icon: Icons.notes_rounded,
      child: SelectableText(i.description, style: context.texts.bodyLarge),
    );

    final schedule = _Section(
      title: 'schedule_and_location'.tr,
      icon: Icons.event_note_rounded,
      child: _Facts(
        facts: [
          _Fact('start_date'.tr, i.startDate.toShort()),
          _Fact('end_date'.tr, i.endDate?.toShort() ?? 'not_set'.tr),
          if (i.durationDays != null)
            _Fact('duration'.tr, 'days_count'.trCount(i.durationDays!)),
          _Fact('location'.tr, i.locationName, wide: true),
        ],
      ),
    );

    final scope = _Section(
      title: 'scope_and_participation'.tr,
      icon: Icons.insights_rounded,
      child: _Facts(
        facts: [
          _Fact('target_beneficiaries'.tr, i.targetBeneficiaries.formatCount()),
          _Fact('budget'.tr, i.budget.formatMoney()),
          if (i.eventsCount != null)
            _Fact('events_count_label'.tr, i.eventsCount!.formatCount()),
          if (i.assignmentsCount != null)
            _Fact('assigned_volunteers'.tr, i.assignmentsCount!.formatCount()),
        ],
      ),
    );

    final record = _Section(
      title: 'ownership_and_record'.tr,
      icon: Icons.badge_outlined,
      child: _Facts(
        facts: [
          _Fact(
            'initiative_organization'.tr,
            i.organization?.name ?? 'not_available'.tr,
            wide: true,
          ),
          if (i.coordinatorName != null)
            _Fact('coordinator'.tr, i.coordinatorName!),
          if (i.createdAt != null)
            _Fact('created_on'.tr, i.createdAt!.toShort()),
          if (i.updatedAt != null)
            _Fact('updated_on'.tr, i.updatedAt!.toShort()),
        ],
      ),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 880;
              final header = _Header(controller: controller, initiative: i);
              if (!twoColumns) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    AppSpacing.gapMd,
                    about,
                    AppSpacing.gapMd,
                    schedule,
                    AppSpacing.gapMd,
                    scope,
                    AppSpacing.gapMd,
                    record,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  AppSpacing.gapMd,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [about, AppSpacing.gapMd, schedule],
                        ),
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [scope, AppSpacing.gapMd, record],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller, required this.initiative});

  final InitiativeDetailsController controller;
  final Initiative initiative;

  @override
  Widget build(BuildContext context) {
    final i = initiative;
    final c = controller;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Semantics(
              header: true,
              child: Text(i.title, style: context.texts.headlineSmall),
            ),
            AppSpacing.gapXs,
            MetaLine(icon: Icons.place_outlined, text: i.locationName),
            MetaLine(icon: Icons.event_outlined, text: initiativeSchedule(i)),
            if (i.organization != null)
              MetaLine(
                icon: Icons.apartment_outlined,
                text: i.organization!.name,
              ),
            if (c.canEdit || c.canDelete) ...[
              AppSpacing.gapMd,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (c.canEdit)
                    FilledButton.tonalIcon(
                      onPressed: c.openEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text('edit_initiative'.tr),
                    ),
                  if (c.canDelete)
                    Obx(
                      () => AppButton(
                        label: 'delete'.tr,
                        icon: Icons.delete_outline_rounded,
                        variant: AppButtonVariant.outlined,
                        isLoading: c.isDeleting.value,
                        onPressed: () async {
                          final ok = await ConfirmDialog.show(
                            title: 'delete_initiative_title'.tr,
                            message: 'delete_initiative_message'.trParams({
                              'title': i.title,
                            }),
                          );
                          if (ok) await c.delete();
                        },
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: context.colors.primary),
                AppSpacing.gapSm,
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: context.texts.titleMedium),
                  ),
                ),
              ],
            ),
            AppSpacing.gapMd,
            child,
          ],
        ),
      ),
    );
  }
}

class _Fact {
  const _Fact(this.label, this.value, {this.wide = false});
  final String label;
  final String value;

  /// Takes a full row (long values such as a location).
  final bool wide;
}

/// Label/value pairs in a responsive grid of fixed-width tiles.
class _Facts extends StatelessWidget {
  const _Facts({required this.facts});

  final List<_Fact> facts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 420 ? 2 : 1;
        final tileWidth =
            (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final f in facts)
              SizedBox(
                width: f.wide ? constraints.maxWidth : tileWidth,
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.label,
                        style: context.texts.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(f.value, style: context.texts.bodyLarge),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
