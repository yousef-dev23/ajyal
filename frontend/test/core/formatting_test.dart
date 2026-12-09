import 'package:ajyal/app/translations/ar.dart';
import 'package:ajyal/app/translations/en.dart';
import 'package:ajyal/core/extensions/date_ext.dart';
import 'package:ajyal/core/extensions/number_ext.dart';
import 'package:ajyal/core/extensions/plural_ext.dart';
import 'package:ajyal/core/extensions/string_ext.dart';
import 'package:ajyal/core/utils/validators.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Messages extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {'en': en, 'ar': ar};
}

void main() {
  setUpAll(() {
    Get.testMode = true;
    Get.addTranslations(_Messages().keys);
  });

  tearDown(() => Get.locale = const Locale('en'));

  group('dates', () {
    test('a picked local date survives the trip through the API', () {
      final picked = DateTime(2027, 1, 1);
      final back = parseApiDate(picked.toApi())!;
      expect(back, picked);
      expect(back.isSameDay(picked), isTrue);
    });

    test('bad or missing values parse to null', () {
      expect(parseApiDate(null), isNull);
      expect(parseApiDate('not a date'), isNull);
    });
  });

  group('digits', () {
    test('Arabic-Indic and Persian digits are normalized', () {
      expect('١٢٣'.normalizeDigits, '123');
      expect('۴۵۶'.normalizeDigits, '456');
      expect('١٬٥٠٠٫٧٥'.normalizeDigits, '1500.75');
    });

    test('numeric parsing accepts either digit system', () {
      expect('٢٥٠'.toIntOrNull, 250);
      expect('1,250'.toIntOrNull, 1250);
      expect('١٢٫٥'.toDoubleOrNull, 12.5);
      expect('abc'.toIntOrNull, isNull);
    });

    test('number validators accept Arabic digits', () {
      Get.locale = const Locale('en');
      expect(Validators.positiveInt('١٢٠'), isNull);
      expect(Validators.positiveInt('٠'), isNotNull);
      expect(Validators.nonNegativeNumber('٥٠٠٫٥'), isNull);
      expect(Validators.maxNumber(100)('١٠١'), isNotNull);
      expect(Validators.maxNumber(100)('100'), isNull);
    });
  });

  group('locale formatting', () {
    test('counts use the active locale grouping', () {
      Get.locale = const Locale('en');
      expect(12500.formatCount(), '12,500');
    });

    test('English plurals pick one/other and the optional zero', () {
      Get.locale = const Locale('en');
      expect('days_count'.trCount(1), '1 day');
      expect('days_count'.trCount(5), '5 days');
      expect('volunteers_count'.trCount(0), 'No volunteers yet');
      expect('beneficiaries_count'.trCount(0), '0 beneficiaries');
    });

    test('Arabic plurals use the CLDR forms', () {
      Get.locale = const Locale('ar');
      expect('days_count'.trCount(1), 'يوم واحد');
      expect('days_count'.trCount(2), 'يومان');
      expect('days_count'.trCount(5), contains('أيام'));
      expect('days_count'.trCount(11), contains('يومًا'));
      expect('days_count'.trCount(100), contains('يوم'));
    });
  });
}
