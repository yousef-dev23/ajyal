import 'package:flutter/widgets.dart' show StringCharacters;

/// String helpers used by validators and display code.
///
/// Custom Dart extension (framework requirement).
extension StringX on String {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  /// Palestinian mobile numbers: 059xxxxxxx or 056xxxxxxx,
  /// also accepted in international form (+970 / +972 / 00970 / 00972).
  static final _phone = RegExp(r'^(?:(?:\+|00)97[02]5|05)[69]\d{7}$');

  bool get isValidEmail => _email.hasMatch(trim());

  bool get isValidPhone =>
      _phone.hasMatch(normalizeDigits.replaceAll(RegExp(r'[\s-]'), ''));

  /// Converts Arabic-Indic (٠-٩) and Eastern Arabic-Indic (۰-۹) digits and
  /// the Arabic decimal separator (٫) to ASCII, so numbers typed on an
  /// Arabic keyboard parse correctly.
  String get normalizeDigits {
    final out = StringBuffer();
    for (final rune in runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        out.writeCharCode(0x30 + rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        out.writeCharCode(0x30 + rune - 0x06F0);
      } else if (rune == 0x066B) {
        out.write('.');
      } else if (rune == 0x066C) {
        // Arabic thousands separator: dropped.
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  /// Parses an integer typed in any digit system; ignores `,` separators.
  int? get toIntOrNull =>
      int.tryParse(normalizeDigits.replaceAll(',', '').trim());

  /// Parses a decimal typed in any digit system; ignores `,` separators.
  double? get toDoubleOrNull =>
      double.tryParse(normalizeDigits.replaceAll(',', '').trim());

  bool get isBlank => trim().isEmpty;

  /// "Yousef Ahmad" → "YA"; used for avatars. Grapheme-safe for Arabic.
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p.characters.first).join().toUpperCase();
  }
}
