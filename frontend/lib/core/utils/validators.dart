import 'package:get/get.dart';

import '../extensions/number_ext.dart';
import '../extensions/string_ext.dart';

/// Form validators. Each returns a translated message, or null when valid.
///
/// Usage: `validator: Validators.compose([Validators.required, Validators.email])`
abstract final class Validators {
  static const int minPasswordLength = 8;

  static String? required(String? value) =>
      (value == null || value.isBlank) ? 'validation_required'.tr : null;

  static String? email(String? value) {
    if (value == null || value.isBlank) return null;
    return value.isValidEmail ? null : 'validation_email'.tr;
  }

  static String? phone(String? value) {
    if (value == null || value.isBlank) return null;
    return value.isValidPhone ? null : 'validation_phone'.tr;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return null;
    return value.length >= minPasswordLength
        ? null
        : 'validation_password_length'.trParams({'min': '$minPasswordLength'});
  }

  static String? Function(String?) minLength(int min) =>
      (value) =>
          (value != null && value.isNotEmpty && value.trim().length < min)
          ? 'validation_min_length'.trParams({'min': '$min'})
          : null;

  static String? Function(String?) matches(
    String Function() other, {
    String messageKey = 'validation_passwords_match',
  }) =>
      (value) => value == other() ? null : messageKey.tr;

  static String? Function(String?) maxLength(int max) =>
      (value) => (value != null && value.trim().length > max)
      ? 'validation_max_length'.trParams({'max': '$max'})
      : null;

  /// Whole number > 0. Accepts Arabic-Indic digits.
  static String? positiveInt(String? value) {
    if (value == null || value.isBlank) return null;
    final n = value.toIntOrNull;
    return (n == null || n <= 0) ? 'validation_positive_number'.tr : null;
  }

  /// Number ≥ 0 (decimals allowed). Accepts Arabic-Indic digits.
  static String? nonNegativeNumber(String? value) {
    if (value == null || value.isBlank) return null;
    final n = value.toDoubleOrNull;
    return (n == null || n < 0) ? 'validation_non_negative_number'.tr : null;
  }

  /// Upper bound for numeric fields; ignores values that do not parse
  /// (combine with [positiveInt] / [nonNegativeNumber]).
  static String? Function(String?) maxNumber(num max) => (value) {
    final n = value?.toDoubleOrNull;
    if (n == null || n <= max) return null;
    return 'validation_max_number'.trParams({'max': max.formatCount()});
  };

  /// Runs validators in order and returns the first error.
  static String? Function(String?) compose(
    List<String? Function(String?)> validators,
  ) => (value) {
    for (final v in validators) {
      final error = v(value);
      if (error != null) return error;
    }
    return null;
  };
}
