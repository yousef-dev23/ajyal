import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'number_ext.dart';

/// Plural-aware translation using the CLDR rules of the active language.
///
/// `'days_count'.trCount(5)` looks up `days_count_few` (Arabic) or
/// `days_count_other` (English), falling back to `<key>_other`, and fills
/// `@count` with the locale-formatted number. Arabic distinguishes zero,
/// one, two, few (3–10), many (11–99) and other, so each language defines
/// only the forms its grammar needs; `_other` is required in every language.
extension PluralTranslationX on String {
  static const forms = ['zero', 'one', 'two', 'few', 'many', 'other'];

  String trCount(int count) {
    final lang = Get.locale?.languageCode ?? 'en';
    final form = Intl.pluralLogic<String>(
      count,
      locale: lang,
      zero: 'zero',
      one: 'one',
      two: 'two',
      few: 'few',
      many: 'many',
      other: 'other',
    );
    // English has no grammatical "zero" form, but a dedicated zero
    // message ("No volunteers yet") is still allowed when defined.
    final candidates = [
      if (count == 0) '${this}_zero',
      '${this}_$form',
      '${this}_other',
    ];
    final params = {'count': count.formatCount()};
    for (final key in candidates) {
      if (key.tr != key) return key.trParams(params);
    }
    return trParams(params);
  }
}
