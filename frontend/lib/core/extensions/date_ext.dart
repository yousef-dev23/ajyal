import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Locale-aware date formatting that follows the active app language.
///
/// Custom Dart extension (framework requirement).
extension DateX on DateTime {
  String get _locale => Get.locale?.languageCode ?? 'en';

  /// "Dec 8, 2026" / "٨ ديسمبر ٢٠٢٦"
  String toShort() => DateFormat.yMMMd(_locale).format(toLocal());

  /// "Dec 8, 2026 14:30"
  String toShortWithTime() =>
      DateFormat.yMMMd(_locale).add_Hm().format(toLocal());

  /// Value sent to the API: ISO-8601 in UTC.
  String toApi() => toUtc().toIso8601String();

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}

/// Parses API timestamps safely; returns null for missing or bad values.
DateTime? parseApiDate(Object? value) =>
    value == null ? null : DateTime.tryParse(value.toString());
