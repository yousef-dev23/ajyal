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

  bool get isValidPhone => _phone.hasMatch(replaceAll(RegExp(r'[\s-]'), ''));

  bool get isBlank => trim().isEmpty;

  /// "Yousef Ahmad" → "YA"; used for avatars. Grapheme-safe for Arabic.
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p.characters.first).join().toUpperCase();
  }
}
