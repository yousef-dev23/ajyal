import 'package:flutter/material.dart';

/// Notification switches stored with the user's preferences.
class NotificationPrefs {
  const NotificationPrefs({
    this.email = true,
    this.inApp = true,
    this.assignmentAlerts = true,
    this.weeklySummary = false,
  });

  final bool email;
  final bool inApp;
  final bool assignmentAlerts;
  final bool weeklySummary;

  NotificationPrefs copyWith({
    bool? email,
    bool? inApp,
    bool? assignmentAlerts,
    bool? weeklySummary,
  }) => NotificationPrefs(
    email: email ?? this.email,
    inApp: inApp ?? this.inApp,
    assignmentAlerts: assignmentAlerts ?? this.assignmentAlerts,
    weeklySummary: weeklySummary ?? this.weeklySummary,
  );

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) =>
      NotificationPrefs(
        email: json['email'] as bool? ?? true,
        inApp: json['inApp'] as bool? ?? true,
        assignmentAlerts: json['assignmentAlerts'] as bool? ?? true,
        weeklySummary: json['weeklySummary'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
    'email': email,
    'inApp': inApp,
    'assignmentAlerts': assignmentAlerts,
    'weeklySummary': weeklySummary,
  };
}

/// `GET /preferences` / `PUT /preferences` payload.
class UserPreferences {
  const UserPreferences({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'ar',
    this.notifications = const NotificationPrefs(),
  });

  final ThemeMode themeMode;
  final String languageCode;
  final NotificationPrefs notifications;

  static ThemeMode parseTheme(Object? value) =>
      switch ('$value'.toLowerCase()) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };

  static String parseLanguage(Object? value) =>
      '$value'.toLowerCase() == 'en' ? 'en' : 'ar';

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        themeMode: parseTheme(json['theme']),
        languageCode: parseLanguage(json['language']),
        notifications: json['notifications'] is Map
            ? NotificationPrefs.fromJson(
                Map<String, dynamic>.from(json['notifications'] as Map),
              )
            : const NotificationPrefs(),
      );

  Map<String, dynamic> toJson() => {
    'theme': themeMode.name,
    'language': languageCode,
    'notifications': notifications.toJson(),
  };
}
