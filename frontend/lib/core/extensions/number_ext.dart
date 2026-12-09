import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Locale-aware number formatting that follows the active app language.
extension NumberX on num {
  String get _locale => Get.locale?.languageCode ?? 'en';

  /// 12500 → "12,500"
  String formatCount() => NumberFormat.decimalPattern(_locale).format(this);

  /// 12500 → "$12,500". Amounts are shown in US dollars; the currency is a
  /// backend/product decision still to be confirmed.
  String formatMoney() => NumberFormat.currency(
    locale: _locale,
    symbol: r'$',
    decimalDigits: this % 1 == 0 ? 0 : 2,
  ).format(this);
}
