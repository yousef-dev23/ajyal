import 'package:ajyal/app/navigation/app_menu.dart';
import 'package:ajyal/app/translations/ar.dart';
import 'package:ajyal/app/translations/en.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

final _placeholder = RegExp(r'@\w+');

/// Plural forms (`key_one`, `key_few`...) are language-specific: Arabic
/// needs zero/one/two/few/many, English only one/other.
final _pluralForm = RegExp(r'_(zero|one|two|few|many|other)$');

bool _isPlural(String key) => _pluralForm.hasMatch(key);
String _pluralBase(String key) => key.replaceFirst(_pluralForm, '');

void main() {
  test('Arabic and English define exactly the same non-plural keys', () {
    final arKeys = ar.keys.where((k) => !_isPlural(k)).toSet();
    final enKeys = en.keys.where((k) => !_isPlural(k)).toSet();
    expect(arKeys.difference(enKeys), isEmpty);
    expect(enKeys.difference(arKeys), isEmpty);
  });

  test('every plural group exists in both languages with an _other form', () {
    final groups = {
      for (final k in [...en.keys, ...ar.keys])
        if (_isPlural(k)) _pluralBase(k),
    };
    for (final base in groups) {
      expect(en.containsKey('${base}_other'), isTrue, reason: 'en $base');
      expect(ar.containsKey('${base}_other'), isTrue, reason: 'ar $base');
    }
  });

  test('plural forms only use the @count placeholder', () {
    for (final map in [en, ar]) {
      for (final e in map.entries.where((e) => _isPlural(e.key))) {
        final params = _placeholder.allMatches(e.value).map((m) => m[0]);
        expect(params.every((p) => p == '@count'), isTrue, reason: e.key);
      }
    }
  });

  test('both languages use the same @placeholders for each key', () {
    for (final key in en.keys.where((k) => !_isPlural(k))) {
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

  test('no placeholder is a prefix of another in the same string', () {
    // GetX replaces placeholders by plain substitution: "@to" would also
    // rewrite the start of "@total".
    for (final map in [en, ar]) {
      for (final e in map.entries) {
        final params = _placeholder
            .allMatches(e.value)
            .map((m) => m[0]!)
            .toSet();
        for (final a in params) {
          for (final b in params) {
            expect(
              a != b && b.startsWith(a),
              isFalse,
              reason: '"${e.key}": $a is a prefix of $b',
            );
          }
        }
      }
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
