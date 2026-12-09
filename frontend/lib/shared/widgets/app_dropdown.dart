import 'package:flutter/material.dart';

/// Option shown by [AppDropdown].
class DropdownOption<T> {
  const DropdownOption(this.value, this.label, {this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

/// Form dropdown for enums (category, status, area, role...).
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    this.value,
    this.icon,
    this.validator,
    this.hint,
    this.helper,
    this.enabled = true,
  });

  final String label;
  final List<DropdownOption<T>> options;
  final ValueChanged<T?> onChanged;
  final T? value;
  final IconData? icon;
  final String? Function(T?)? validator;
  final String? hint;
  final String? helper;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      // Rebuild when the value changes from outside (e.g. "clear filters").
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      validator: validator,
      onChanged: enabled ? onChanged : null,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        helperMaxLines: 2,
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
      items: [
        for (final o in options)
          DropdownMenuItem<T>(
            value: o.value,
            child: Row(
              children: [
                if (o.icon != null) ...[
                  Icon(o.icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(o.label, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
      ],
    );
  }
}
