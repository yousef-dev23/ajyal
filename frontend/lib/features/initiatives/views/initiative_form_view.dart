import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions/context_ext.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_date_picker.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/responsive_scaffold.dart';
import '../../../shared/widgets/states.dart';
import '../controllers/initiative_form_controller.dart';
import '../models/initiative.dart';

typedef _C = InitiativeFormController;

class InitiativeFormView extends GetView<InitiativeFormController> {
  const InitiativeFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return PopScope(
      // Back (app bar, system, browser) asks before discarding changes.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) c.cancel();
      },
      child: ResponsiveScaffold(
        title: (c.isEdit ? 'edit_initiative' : 'new_initiative').tr,
        body: Obx(() {
          // Read the observables first: `isEdit &&` would short-circuit and
          // leave this Obx with nothing to observe in create mode.
          final loading = c.isLoading.value;
          final loadError = c.loadError.value;
          if (c.isEdit && loading) {
            return LoadingView(message: 'loading'.tr);
          }
          if (c.isEdit && loadError != null) {
            return ErrorView(message: loadError, onRetry: c.loadInitiative);
          }
          return _FormBody(controller: c);
        }),
      ),
    );
  }
}

class _FormBody extends StatelessWidget {
  const _FormBody({required this.controller});

  final InitiativeFormController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final digits = FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]'));
    final decimal = FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.٫]'));

    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: AppSpacing.pagePadding(context.screenWidth),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Form(
            key: c.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  (c.isEdit ? 'edit_initiative_intro' : 'new_initiative_intro')
                      .tr,
                  style: context.texts.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  'required_fields_hint'.tr,
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.gapLg,

                // ── Basic information ─────────────────────────────────────
                _Section(
                  title: 'section_basic_info'.tr,
                  icon: Icons.info_outline_rounded,
                  children: [
                    AppTextField(
                      controller: c.titleCtrl,
                      label: '${'initiative_title'.tr} *',
                      icon: Icons.title_rounded,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(_C.titleMax),
                      ],
                      validator: Validators.compose([
                        Validators.required,
                        Validators.minLength(_C.titleMin),
                        Validators.maxLength(_C.titleMax),
                      ]),
                    ),
                    AppTextField(
                      controller: c.descriptionCtrl,
                      label: '${'initiative_description'.tr} *',
                      hint: 'initiative_description_hint'.tr,
                      icon: Icons.notes_rounded,
                      maxLines: 6,
                      minLines: 4,
                      maxLength: _C.descriptionMax,
                      keyboardType: TextInputType.multiline,
                      validator: Validators.compose([
                        Validators.required,
                        Validators.minLength(_C.descriptionMin),
                        Validators.maxLength(_C.descriptionMax),
                      ]),
                    ),
                    _Pair(
                      first: Obx(
                        () => AppDropdown<InitiativeCategory>(
                          label: '${'initiative_category'.tr} *',
                          icon: Icons.category_outlined,
                          value: c.category.value,
                          options: [
                            for (final cat in InitiativeCategory.values)
                              DropdownOption(
                                cat,
                                cat.labelKey.tr,
                                icon: cat.icon,
                              ),
                          ],
                          validator: (v) =>
                              v == null ? 'validation_required'.tr : null,
                          onChanged: (v) => c.category.value = v,
                        ),
                      ),
                      second: Obx(
                        () => AppDropdown<InitiativeStatus>(
                          label: '${'initiative_status'.tr} *',
                          icon: Icons.flag_outlined,
                          value: c.status.value,
                          helper: c.isEdit ? null : 'status_create_hint'.tr,
                          options: [
                            for (final s in c.statusOptions)
                              DropdownOption(s, s.labelKey.tr),
                          ],
                          onChanged: (v) {
                            if (v != null) c.status.value = v;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,

                // ── Organization, place and time ──────────────────────────
                _Section(
                  title: 'section_where_when'.tr,
                  icon: Icons.place_outlined,
                  children: [
                    _OrganizationField(controller: c),
                    AppTextField(
                      controller: c.locationCtrl,
                      label: '${'location'.tr} *',
                      hint: 'location_hint'.tr,
                      icon: Icons.place_outlined,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(_C.locationMax),
                      ],
                      validator: Validators.compose([
                        Validators.required,
                        Validators.minLength(2),
                        Validators.maxLength(_C.locationMax),
                      ]),
                    ),
                    _Pair(
                      first: Obx(
                        () => AppDatePicker(
                          label: '${'start_date'.tr} *',
                          value: c.startDate.value,
                          onChanged: c.setStartDate,
                          validator: c.validateStartDate,
                        ),
                      ),
                      second: Obx(
                        () => AppDatePicker(
                          fieldKey: c.endDateFieldKey,
                          label: 'end_date'.tr,
                          helper: 'end_date_hint'.tr,
                          icon: Icons.event_available_outlined,
                          value: c.endDate.value,
                          clearable: true,
                          firstDate: c.startDate.value,
                          onChanged: c.setEndDate,
                          validator: c.validateEndDate,
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,

                // ── Scope and budget ──────────────────────────────────────
                _Section(
                  title: 'section_scope'.tr,
                  icon: Icons.insights_rounded,
                  children: [
                    _Pair(
                      first: AppTextField(
                        controller: c.beneficiariesCtrl,
                        label: '${'target_beneficiaries'.tr} *',
                        icon: Icons.people_alt_outlined,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textDirection: TextDirection.ltr,
                        inputFormatters: [digits],
                        validator: Validators.compose([
                          Validators.required,
                          Validators.positiveInt,
                          Validators.maxNumber(_C.beneficiariesMax),
                        ]),
                      ),
                      second: AppTextField(
                        controller: c.budgetCtrl,
                        label: '${'budget_usd'.tr} *',
                        icon: Icons.payments_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textDirection: TextDirection.ltr,
                        inputFormatters: [decimal],
                        validator: Validators.compose([
                          Validators.required,
                          Validators.nonNegativeNumber,
                          Validators.maxNumber(_C.budgetMax),
                        ]),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapLg,
                _Actions(controller: c),
                AppSpacing.gapLg,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrganizationField extends StatelessWidget {
  const _OrganizationField({required this.controller});

  final InitiativeFormController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Obx(() {
      if (c.organizationsError.value != null && c.organizations.isEmpty) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: '${'initiative_organization'.tr} *',
            prefixIcon: const Icon(Icons.apartment_outlined),
            errorText: c.organizationsError.value,
            errorMaxLines: 3,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: c.loadOrganizations,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('retry'.tr),
            ),
          ),
        );
      }
      final loading = c.organizationsLoading.value;
      return AppDropdown<String>(
        label: '${'initiative_organization'.tr} *',
        icon: Icons.apartment_outlined,
        enabled: !loading,
        hint: loading ? 'loading'.tr : null,
        value: c.organizations.any((o) => o.id == c.organizationId.value)
            ? c.organizationId.value
            : null,
        options: [
          for (final o in c.organizations) DropdownOption(o.id, o.name),
        ],
        validator: (v) => v == null ? 'validation_required'.tr : null,
        onChanged: (v) => c.organizationId.value = v,
      );
    });
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.controller});

  final InitiativeFormController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final save = Obx(
      () => AppButton(
        label: (c.isEdit ? 'save_changes' : 'create_initiative').tr,
        icon: c.isEdit ? Icons.save_outlined : Icons.add_rounded,
        isLoading: c.isSaving.value,
        onPressed: c.save,
        expand: context.isMobile,
      ),
    );
    final cancel = Obx(
      () => AppButton(
        label: 'cancel'.tr,
        variant: AppButtonVariant.outlined,
        onPressed: c.isSaving.value ? null : c.cancel,
        expand: context.isMobile,
      ),
    );
    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [save, AppSpacing.gapSm, cancel],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [cancel, AppSpacing.gapSm, save],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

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
            AppSpacing.gapLg,
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) AppSpacing.gapMd,
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Two fields side by side when there is room, stacked otherwise.
class _Pair extends StatelessWidget {
  const _Pair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, AppSpacing.gapMd, second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            AppSpacing.gapMd,
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
