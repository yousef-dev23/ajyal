import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/extensions/date_ext.dart';

/// Date form field: opens the Material date picker (localized, RTL-aware)
/// and takes part in `Form` validation like any other field.
///
/// The value is owned by the caller: pass [value] and update it in
/// [onChanged]; outside changes (e.g. data loaded for editing) are picked
/// up automatically. Pass [fieldKey] to validate this field on its own
/// (`fieldKey.currentState?.validate()`), e.g. when a related field changes.
class AppDatePicker extends StatefulWidget {
  const AppDatePicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.fieldKey,
    this.validator,
    this.firstDate,
    this.lastDate,
    this.icon = Icons.event_outlined,
    this.helper,
    this.clearable = false,
    this.enabled = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final GlobalKey<FormFieldState<DateTime>>? fieldKey;
  final String? Function(DateTime?)? validator;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final IconData icon;
  final String? helper;
  final bool clearable;
  final bool enabled;

  @override
  State<AppDatePicker> createState() => _AppDatePickerState();
}

class _AppDatePickerState extends State<AppDatePicker> {
  late GlobalKey<FormFieldState<DateTime>> _key =
      widget.fieldKey ?? GlobalKey<FormFieldState<DateTime>>();

  static final _defaultFirst = DateTime(2020);
  static DateTime get _defaultLast =>
      DateTime(DateTime.now().year + 10, 12, 31);

  @override
  void didUpdateWidget(AppDatePicker old) {
    super.didUpdateWidget(old);
    if (widget.fieldKey != null && widget.fieldKey != _key) {
      _key = widget.fieldKey!;
    }
    if (_key.currentState?.value != widget.value) {
      // didChange notifies the parent Form, which must not happen while
      // the tree is building; sync right after this frame instead.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final field = _key.currentState;
        if (mounted && field != null && field.value != widget.value) {
          field.didChange(widget.value);
        }
      });
    }
  }

  Future<void> _pick(FormFieldState<DateTime> field) async {
    var first = widget.firstDate ?? _defaultFirst;
    var last = widget.lastDate ?? _defaultLast;
    final initial = field.value ?? DateTime.now();
    // Never hide an existing value outside the allowed range.
    if (initial.isBefore(first)) first = initial;
    if (initial.isAfter(last)) last = initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: widget.label,
    );
    if (picked != null && mounted) {
      field.didChange(picked);
      widget.onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: _key,
      initialValue: widget.value,
      validator: widget.validator,
      enabled: widget.enabled,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final current = field.value;
        return Semantics(
          button: true,
          label: widget.label,
          value: current?.toShort(),
          child: InkWell(
            onTap: widget.enabled ? () => _pick(field) : null,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              isEmpty: current == null,
              decoration: InputDecoration(
                labelText: widget.label,
                helperText: widget.helper,
                errorText: field.errorText,
                enabled: widget.enabled,
                prefixIcon: Icon(widget.icon),
                suffixIcon:
                    widget.clearable && current != null && widget.enabled
                    ? IconButton(
                        tooltip: 'clear_date'.tr,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          field.didChange(null);
                          widget.onChanged(null);
                        },
                      )
                    : const Icon(Icons.calendar_month_outlined),
              ),
              child: Text(
                current?.toShort() ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      },
    );
  }
}
