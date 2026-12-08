import 'package:ajyal/app/navigation/app_menu.dart';
import 'package:ajyal/app/translations/ar.dart';
import 'package:ajyal/app/translations/en.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

final _placeholder = RegExp(r'@\w+');

void main() {
  test('Arabic and English define exactly the same keys', () {
    expect(ar.keys.toSet().difference(en.keys.toSet()), isEmpty);
    expect(en.keys.toSet().difference(ar.keys.toSet()), isEmpty);
  });

  test('both languages use the same @placeholders for each key', () {
    for (final key in en.keys) {
      final enParams = _placeholder
          .allMatches(en[key]!)
          .map((m) => m[0])
          .toSet();
      final arParams = _placeholder
          .allMatches(ar[key]!)
          .map((m) => m[0])
          .toSet();
      expect(arParams, enParams, reason: 'placeholders differ for "$key"');
    }
  });

  test('no translation is empty', () {
    expect(en.entries.where((e) => e.value.trim().isEmpty), isEmpty);
    expect(ar.entries.where((e) => e.value.trim().isEmpty), isEmpty);
  });

  test('every menu label, section and role has a translation', () {
    final keys = <String>{
      for (final i in AppMenu.items) i.labelKey,
      for (final s in MenuSection.values) AppMenu.sectionLabelKey(s),
      for (final r in UserRole.values) r.labelKey,
    };
    for (final k in keys) {
      expect(en.containsKey(k), isTrue, reason: 'missing "$k"');
    }
  });
}
