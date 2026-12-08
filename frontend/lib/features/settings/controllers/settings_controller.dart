import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/extensions/get_snack_ext.dart';
import '../../../core/storage/session_storage.dart';
import '../data/preferences_repository.dart';
import '../models/user_preferences.dart';

/// Theme, language and notification preferences (registered as permanent).
///
/// Theme and language are cached locally for an instant start and, when a
/// session exists, saved to the server so they follow the user across devices.
class SettingsController extends GetxController {
  SettingsController(this._repo, this._session);

  final PreferencesRepository _repo;
  final SessionStorage _session;

  static const supportedLanguages = ['ar', 'en'];
  static const defaultLanguage = 'ar';

  late final Rx<ThemeMode> themeMode = UserPreferences.parseTheme(
    _session.themeMode,
  ).obs;
  late final RxString languageCode = UserPreferences.parseLanguage(
    _session.languageCode ?? defaultLanguage,
  ).obs;
  final notifications = const NotificationPrefs().obs;

  final isLoading = false.obs;
  final isSaving = false.obs;

  Locale get locale => Locale(languageCode.value);
  bool get isArabic => languageCode.value == 'ar';

  UserPreferences get current => UserPreferences(
    themeMode: themeMode.value,
    languageCode: languageCode.value,
    notifications: notifications.value,
  );

  Future<void> setThemeMode(ThemeMode mode, {bool silent = false}) async {
    if (mode == themeMode.value) return;
    _applyTheme(mode);
    await _sync(silent: silent);
  }

  Future<void> toggleTheme({bool silent = true}) {
    final isDark =
        themeMode.value == ThemeMode.dark ||
        (themeMode.value == ThemeMode.system && Get.isPlatformDarkMode);
    return setThemeMode(
      isDark ? ThemeMode.light : ThemeMode.dark,
      silent: silent,
    );
  }

  Future<void> setLanguage(String code, {bool silent = false}) async {
    final next = UserPreferences.parseLanguage(code);
    if (next == languageCode.value) return;
    await _applyLanguage(next);
    await _sync(silent: silent);
  }

  Future<void> toggleLanguage({bool silent = true}) =>
      setLanguage(isArabic ? 'en' : 'ar', silent: silent);

  Future<void> setNotifications(NotificationPrefs prefs) async {
    final previous = notifications.value;
    notifications.value = prefs;
    final ok = await _sync(silent: false);
    if (!ok) notifications.value = previous;
  }

  /// `GET /preferences` after sign-in. Failures keep the local values.
  Future<void> loadFromServer() async {
    if (!_session.hasToken) return;
    isLoading.value = true;
    try {
      await _applyAll(await _repo.fetch());
    } on ApiException catch (_) {
      // Non-blocking: the app stays usable with cached preferences.
    } finally {
      isLoading.value = false;
    }
  }

  /// `DELETE /preferences`, then reload the server defaults.
  Future<void> resetToDefaults() async {
    isSaving.value = true;
    try {
      await _repo.reset();
      await _applyAll(await _repo.fetch());
      Get.success('preferences_reset'.tr);
    } on ApiException catch (e) {
      Get.failure(e.message);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _applyAll(UserPreferences prefs) async {
    _applyTheme(prefs.themeMode);
    await _applyLanguage(prefs.languageCode);
    notifications.value = prefs.notifications;
  }

  void _applyTheme(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    _session.saveThemeMode(mode.name);
  }

  Future<void> _applyLanguage(String code) async {
    languageCode.value = code;
    await _session.saveLanguageCode(code);
    await Get.updateLocale(Locale(code));
  }

  /// Saves the current preferences to the server when signed in.
  Future<bool> _sync({required bool silent}) async {
    if (!_session.hasToken) return true;
    isSaving.value = true;
    try {
      await _repo.save(current);
      return true;
    } on ApiException catch (e) {
      if (!silent) Get.failure(e.message);
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
