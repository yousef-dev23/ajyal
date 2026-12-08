import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import '../features/settings/controllers/settings_controller.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
import 'translations/app_translations.dart';

class AjyalApp extends StatelessWidget {
  const AjyalApp({super.key, this.initialRoute = Routes.splash});

  /// Always the splash in production (it restores the session first);
  /// tests may start elsewhere.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    return GetMaterialApp(
      title: 'AJYAL',
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      unknownRoute: AppPages.unknownRoute,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 180),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode.value,
      translations: AppTranslations(),
      locale: settings.locale,
      fallbackLocale: const Locale('en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      // Material/Cupertino texts in Arabic and automatic RTL.
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
